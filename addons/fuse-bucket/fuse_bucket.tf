################################################################
#                  Bucket
################################################################

resource "random_id" "self" {
  byte_length = 4
}

resource "google_storage_bucket" "self" {
  name                        = "${local.name}-gcs-fuse-${random_id.self.hex}"
  location                    = "US" # Setting this to "US" makes it a multi-regional bucket
  uniform_bucket_level_access = true
  force_destroy               = true

  versioning {
    enabled = true
  }
}

resource "google_storage_bucket_iam_binding" "self" {
  bucket = google_storage_bucket.self.name
  role   = "roles/storage.objectUser"
  members = [
    "principal://iam.googleapis.com/projects/${data.google_project.project.number}/locations/global/workloadIdentityPools/${var.project}.svc.id.goog/subject/ns/${kubernetes_namespace.self.metadata[0].name}/sa/${kubernetes_service_account.self.metadata[0].name}"
  ]
}

output "bucket" {
  value = google_storage_bucket.self.name
}
