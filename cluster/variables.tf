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
#                  VPC
################################################################

variable "private_ip_google_access" {
  type        = bool
  default     = true
}

variable "subnet_ip_range" {
  type        = string
  default     = "10.128.0.0/20"
}

variable "pods_ip_range" {
  type        = string
  default     = "10.11.0.0/21"
}

variable "services_ip_range" {
  type        = string
  default     = "10.12.0.0/21"
}

variable "master_ip_range" {
  type        = string
  default     = "10.13.0.0/28"
}

variable "authorized_network" {
  default     = "0.0.0.0/0"
}

variable "bastion_private_ip" {
  description = "Reserve IP Address for Bastion Host"
  default     = "10.128.15.15"
}

################################################################
#                  GKE
################################################################

variable "cluster_name" {
  type        = string
  default     = "gke"
}

variable "node_version" {
  default     = "1.30.6-gke.1125000"
}

variable "machine_type" {
  type        = string
  default     = "e2-small" # "e2-medium"
}

variable "enable_autopilot" {
  type        = bool
  default     = false
}

variable "private_cluster_enabled" {
  type    = bool
  default = false
}

variable "single_zone_cluster" {
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  type        = bool
  default     = false
}

variable "autoscaling" {
  type = object({
    enabled         = bool
    min_node_count  = optional(number, 1)
    max_node_count  = optional(number, 3)
    location_policy = optional(string, "ANY")
  })
  default = {
    enabled = false
  }
}

variable "vpa_enabled" {
  type        = bool
  default     = false
}

variable "filestore_csi_driver" {
  type        = bool
  default     = false
}

variable "fuse_csi_driver" {
  type        = bool
  default     = false
}

variable "gke_backup_agent" {
  type        = bool
  default     = false
}

variable "workload_identity_config" {
  type        = bool
  default     = false
}

variable "monitoring_enabled_components" {
  type        = list(string)
  default     = []
  validation {
    condition = alltrue([
      for c in var.monitoring_enabled_components :
      contains([
        "SYSTEM_COMPONENTS",
        "APISERVER",
        "SCHEDULER",
        "CONTROLLER_MANAGER",
        "STORAGE",
        "HPA",
        "POD",
        "DAEMONSET",
        "DEPLOYMENT",
        "STATEFULSET",
        "WORKLOADS",
        "KUBELET",
        "CADVISOR",
        "DCGM"
      ], c)
    ])
    error_message = "Valid values are SYSTEM_COMPONENTS, APISERVER, SCHEDULER, CONTROLLER_MANAGER, STORAGE, HPA, POD, DAEMONSET, DEPLOYMENT, STATEFULSET, WORKLOADS, KUBELET, CADVISOR and DCGM."
  }
}

variable "monitoring_enable_observability_metrics" {
  type        = bool
  default     = false
}

variable "monitoring_enable_observability_relay" {
  type        = bool
  default     = false
}

variable "monitoring_enable_managed_prometheus" {
  type        = bool
  default     = null
}

variable "logging_enabled_components" {
  type        = list(string)
  default     = []
  validation {
    condition = alltrue([
      for c in var.logging_enabled_components :
      contains([
        "SYSTEM_COMPONENTS",
        "APISERVER",
        "CONTROLLER_MANAGER",
        "SCHEDULER",
        "KCP_CONNECTION",
        "KCP_SSHD",
        "WORKLOADS"
      ], c)
    ])
    error_message = "Valid values are SYSTEM_COMPONENTS, APISERVER, CONTROLLER_MANAGER, SCHEDULER, KCP_CONNECTION, KCP_SSHD and WORKLOADS."
  }
}
