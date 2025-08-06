locals {
  name         = "${var.team}-${var.environment}"
  cluster_name = "${local.name}-${var.cluster_name}"

  # tags = {
  #   owners      = var.team
  #   environment = var.environment
  #   # "kubernetes.io/cluster/${local.cluster_name}" = "owned"
  #   # "karpenter.sh/discovery"                      = "${local.name}-${var.cluster_name}"
  # }

  linux_node_pools_labels = {
    "nodepool-type" = "system"
    "environment"   = var.environment
    "nodepoolos"    = "linux"
    "app"           = "system-apps"
  }

  logmon_config_is_set = length(var.logging_enabled_components) > 0 || length(var.monitoring_enabled_components) > 0 || var.monitoring_enable_managed_prometheus != null
}
