# The four original add-ons remain in module.eks. Never declare them twice.
resource "aws_eks_addon" "phase1_ebs" {
  count                       = var.phase1.ebs ? 1 : 0
  cluster_name                = module.eks.cluster_name
  addon_name                  = "aws-ebs-csi-driver"
  addon_version               = var.phase1.ebs_version
  resolve_conflicts_on_create = "NONE"
  resolve_conflicts_on_update = "PRESERVE"
  tags                        = local.tags
  depends_on                  = [module.eks, aws_eks_pod_identity_association.phase1]
}
resource "aws_eks_addon" "phase1_metrics" {
  count                       = var.phase1.metrics ? 1 : 0
  cluster_name                = module.eks.cluster_name
  addon_name                  = "metrics-server"
  addon_version               = var.phase1.metrics_version
  resolve_conflicts_on_create = "NONE"
  resolve_conflicts_on_update = "PRESERVE"
  tags                        = local.tags
  depends_on                  = [module.eks]
}
