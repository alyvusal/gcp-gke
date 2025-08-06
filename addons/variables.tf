################################################################
#                  Global
################################################################

variable "project" {}

variable "region" {
  default = "us-central1"
}

variable "environment" {
  type        = string
  default     = "dev"
}

variable "team" {
  type        = string
  default     = "devops"
}

################################################################
#                  GKE
################################################################

variable "cluster_name" {
  type        = string
  default     = "gke"
}
