locals {
  name         = "${var.team}-${var.environment}"
  cluster_name = "${local.name}-${var.cluster_name}"
}
