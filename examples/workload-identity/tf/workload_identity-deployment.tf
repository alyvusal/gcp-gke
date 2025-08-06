################################################################
#                  Deployment
################################################################
locals {
  sa_name = "WID GCPIAM SA"
}

# https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account
# Create GCP IAM Service Account
resource "google_service_account" "self" {
  account_id   = replace(lower(local.sa_name), " ", "-")
  display_name = local.sa_name
}

# https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam#google_project_iam_binding
# Add IAM Roles to GCP IAM Service Account (add-iam-policy-binding)
resource "google_project_iam_binding" "self" {
  project = var.project
  role    = "roles/compute.viewer" # just an example

  members = [
    "serviceAccount:${google_service_account.self.email}",
  ]
}

resource "kubernetes_namespace" "self" {
  metadata {
    name = "${local.name}-workload-identity-ns"
  }
}

resource "kubernetes_service_account" "self" {
  metadata {
    name      = "${local.name}-workload-identity-sa"
    namespace = kubernetes_namespace.self.metadata[0].name
    annotations = {
      "iam.gke.io/gcp-service-account" = "${google_service_account.self.email}"
    }
  }
}

# https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account_iam
resource "google_service_account_iam_binding" "self" {
  service_account_id = google_service_account.self.name
  role               = "roles/iam.workloadIdentityUser" # just an example

  members = [
    "serviceAccount:${var.project}.svc.id.goog[${kubernetes_namespace.self.metadata[0].name}/${kubernetes_service_account.self.metadata[0].name}]",
  ]
}
