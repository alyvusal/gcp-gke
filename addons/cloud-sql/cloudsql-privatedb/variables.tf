variable "gcp_project" {
  type        = string
  default     = "training"
}

variable "gcp_region1" {
  type        = string
  default     = "us-east1"
}

variable "environment" {
  type        = string
  default     = "dev"
}
variable "team" {
  type        = string
  default     = "devops"
}

variable "cloudsql_database_version" {
  type        = string
  default     = "MYSQL_8_0"
}



