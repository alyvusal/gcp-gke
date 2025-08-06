data "google_project" "project" {}

data "terraform_remote_state" "gke" {
  backend = "gcs"
  config = {
    bucket = "terraform-alyvusal"
    prefix = "terraform/prod"
  }
}

data "google_container_cluster" "gke" {
  name     = data.terraform_remote_state.gke.outputs.cluster.name
  location = data.terraform_remote_state.gke.outputs.cluster.region
}

data "google_client_config" "default" {} # Resource: Access the configuration of the Google Cloud provider.
