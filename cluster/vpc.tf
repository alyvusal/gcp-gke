####################################################
#                  VPC & SUbnets
####################################################
resource "google_compute_network" "self" {
  name                    = "${local.name}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "self" {
  name                     = "${local.name}-${var.region}-subnet"
  network                  = google_compute_network.self.id
  ip_cidr_range            = var.subnet_ip_range
  private_ip_google_access = var.private_ip_google_access

  secondary_ip_range {
    range_name    = "kubernetes-pod-range"
    ip_cidr_range = var.pods_ip_range
  }

  secondary_ip_range {
    range_name    = "kubernetes-services-range"
    ip_cidr_range = var.services_ip_range
  }
}

####################################################
#                  Firewall Rules
####################################################

resource "google_compute_firewall" "fw_ssh" {
  name = "fw-rule-allow-ssh-22"
  allow {
    ports    = ["22"]
    protocol = "tcp"
  }
  direction     = "INGRESS"
  network       = google_compute_network.self.id
  priority      = 1000
  source_ranges = [var.authorized_network]
  target_tags   = ["ssh-tag"]
}

####################################################
#                  Router & NAT
####################################################

resource "google_compute_router" "self" {
  count = var.private_cluster_enabled ? 1 : 0

  name    = "${local.name}-${var.region}-cloud-router"
  network = google_compute_network.self.id
}

resource "google_compute_router_nat" "cloud_nat" {
  count = var.private_cluster_enabled ? 1 : 0

  name                               = "${local.name}-${var.region}-cloud-nat"
  router                             = google_compute_router.self[0].name
  region                             = google_compute_router.self[0].region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ALL"
  }
}
