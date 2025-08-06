
data "terraform_remote_state" "gke" {
  backend = "gcs"
  config = {
    bucket = "terraform"
    prefix = "dev/gke-cluster-private-autopilot"
  }
}

output "p1_gke_cluster_name" {
  value = data.terraform_remote_state.gke.outputs.gke_cluster_name
}

output "p1_gke_cluster_location" {
  value = data.terraform_remote_state.gke.outputs.gke_cluster_location
}

data "terraform_remote_state" "cloudsql" {
  backend = "gcs"
  config = {
    bucket = "terraform"
    prefix = "cloudsql/privatedb"
  }
}

output "cloudsql_privateip" {
  value       = data.terraform_remote_state.cloudsql.outputs.cloudsql_db_private_ip
}

output "cloudsql_mydb_schema" {
  value = data.terraform_remote_state.cloudsql.outputs.mydb_schema
}

output "cloudsql_mydb_user" {
  value = data.terraform_remote_state.cloudsql.outputs.mydb_user
}

output "cloudsql_mydb_password" {
  value     = data.terraform_remote_state.cloudsql.outputs.mydb_password
  sensitive = true
}