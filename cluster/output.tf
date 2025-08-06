################################################################
#                  Global
################################################################

output "project" {
  value = var.project
}

################################################################
#                  GKE
################################################################

output "cluster" {
  value = {
    name      = google_container_cluster.self.name
    region    = google_container_cluster.self.location
    endpoint  = google_container_cluster.self.endpoint
    version   = google_container_cluster.self.master_version
    locations = var.single_zone_cluster ? google_container_cluster.self.node_locations : data.google_compute_zones.available.names
  }
}

################################################################
#                  Node Pools
################################################################

output "nodepool" {
  description = "GKE Linux Node Pool Infi"
  value = {
    id        = google_container_node_pool.self.id
    version   = google_container_node_pool.self.version
    locations = google_container_node_pool.self.node_locations
  }
}

output "bastion" {
  value     = var.enable_private_endpoint ? google_compute_instance.bastion : null
  sensitive = true
}
