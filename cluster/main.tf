####################################################
#                  API
####################################################

resource "google_project_service" "gkebackup" {
  count = var.gke_backup_agent ? 1 : 0

  project = var.project
  service = "gkebackup.googleapis.com"
}

####################################################
#                  GKE
####################################################

data "google_compute_zones" "available" {
  status = "UP"
}

resource "google_container_cluster" "self" {
  name                = "${local.name}-gke"
  location            = var.region
  node_locations      = var.single_zone_cluster ? null : data.google_compute_zones.available.names
  enable_autopilot    = var.enable_autopilot ? var.enable_autopilot : null # To suppress error: "remove_default_node_pool": conflicts with enable_autopilot
  initial_node_count  = 1
  network             = google_compute_network.self.self_link
  subnetwork          = google_compute_subnetwork.self.self_link
  deletion_protection = false # In production, change it to true (Enable it to avoid accidental deletion)
  # node_version        = var.node_version

  # We can't create a cluster with no node pool defined, but recommended that node pools be created and managed as separate resources.
  # This allows node pools to be added and removed without recreating the cluster.
  # Node pools defined directly in the google_container_cluster resource cannot be removed without re-creating the cluster.
  # So we create the smallest possible default node pool and immediately delete it.
  remove_default_node_pool = var.enable_autopilot ? null : true

  dynamic "private_cluster_config" {
    for_each = var.private_cluster_enabled ? [1] : []
    content {
      enable_private_endpoint = var.enable_private_endpoint
      enable_private_nodes    = true
      # This range must not overlap with any other ranges in use within the cluster's network, and it must be a /28 subnet
      master_ipv4_cidr_block = var.master_ip_range
    }
  }

  # This field will default a new cluster to routes-based, where ip_allocation_policy is not defined.
  # cluster_ipv4_cidr  = var.pods_ip_range     # Leave blank to have one automatically chosen or specify a /14 block in 10.0.0.0/8.
  # services_ipv4_cidr = var.services_ip_range #  Service addresses are typically put in the last /16 from the container CIDR.

  # https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/container_cluster#nested_ip_allocation_policy
  ip_allocation_policy {
    # subnetwork to use for pod IP addresses, use one of below setting
    # when cretaed inline, range must be from subnet range
    #cluster_ipv4_cidr_block  = var.pods_ip_range  # create inline, Set to blank to have a range chosen with the default size (/14)
    cluster_secondary_range_name = google_compute_subnetwork.self.secondary_ip_range[0].range_name # use pre-created

    # subnetwork to use for service ClusterIP, use one of below setting
    # when cretaed inline, range must be from subnet range
    #services_ipv4_cidr_block = var.services_ip_range  # create inline, Set to blank to have a range chosen with the default size (/14)
    services_secondary_range_name = google_compute_subnetwork.self.secondary_ip_range[1].range_name # use pre-created
  }

  master_authorized_networks_config {
    gcp_public_cidrs_access_enabled      = var.private_cluster_enabled && var.enable_private_endpoint ? false : true
    private_endpoint_enforcement_enabled = true
    cidr_blocks {
      cidr_block   = var.private_cluster_enabled && var.enable_private_endpoint ? "${var.bastion_private_ip}/32" : var.authorized_network
      display_name = "Authorized-Network"
    }
  }

  # VPA enabled by default in Autopilot cluster, add if clause not to set inf autopilot enabled
  dynamic "vertical_pod_autoscaling" {
    for_each = var.enable_autopilot ? [1] : []
    content {
      enabled = true
    }
  }

  dynamic "workload_identity_config" {
    for_each = var.workload_identity_config || var.fuse_csi_driver ? [1] : []
    content {
      workload_pool = "${var.project}.svc.id.goog"
    }
  }

  addons_config {
    # gce_persistent_disk_csi_driver_config {
    #   enabled = true
    # }
    # network_policy_config {
    #   disabled = true
    # }
    dynamic "gcp_filestore_csi_driver_config" {
      for_each = var.filestore_csi_driver ? [1] : []
      content {
        enabled = true
      }
    }
    dynamic "gcs_fuse_csi_driver_config" {
      for_each = var.fuse_csi_driver ? [1] : []
      content {
        enabled = true
      }
    }
    dynamic "gke_backup_agent_config" {
      for_each = var.gke_backup_agent ? [1] : []
      content {
        enabled = true
      }
    }
  }

  dynamic "monitoring_config" {
    for_each = local.logmon_config_is_set ? [1] : []
    content {
      enable_components = var.monitoring_enabled_components
      managed_prometheus {
        enabled = var.monitoring_enable_managed_prometheus == null ? false : var.monitoring_enable_managed_prometheus
      }
      advanced_datapath_observability_config {
        enable_metrics = var.monitoring_enable_observability_metrics
        enable_relay   = var.monitoring_enable_observability_relay
      }
    }
  }

  dynamic "logging_config" {
    for_each = length(var.logging_enabled_components) > 0 ? [1] : []

    content {
      enable_components = var.logging_enabled_components
    }
  }
}

####################################################
#                  GKE Node Pool
####################################################

resource "google_service_account" "gke_sa" {
  account_id   = "${local.name}-gke-sa"
  display_name = "${local.name} GKE Service Account"
}

resource "google_container_node_pool" "self" {
  name     = "${local.name}-node-pool-${var.region}"
  location = var.region
  cluster  = google_container_cluster.self.name


  # In regional or multi-zonal clusters, this is the number of nodes per zone
  # Used only at creation
  initial_node_count = 1

  # The number of nodes per instance group. This field can be used to update the number of
  # nodes per instance group but should not be used alongside autoscaling
  # Maintains the node count after creation
  # node_count = 1

  dynamic "autoscaling" {
    for_each = var.autoscaling.enabled ? [1] : []
    content {
      min_node_count  = var.autoscaling.min_node_count
      max_node_count  = var.autoscaling.max_node_count
      location_policy = var.autoscaling.location_policy
    }
  }
  node_config {
    preemptible  = true # Spot, instances that are priced lower than standard VMs and provide no guarantee of availability
    machine_type = var.machine_type
    # Google recommends custom service accounts that have cloud-platform scope and permissions granted via IAM Roles.
    service_account = google_service_account.gke_sa.email

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    tags = [
      tolist(google_compute_firewall.fw_ssh.target_tags)[0] # add same tags from fw ssh rule
    ]
  }
}
