locals {
  phase1_bindings = {
    for key, binding in {
      ebs = { enabled = var.phase1.ebs, namespace = "kube-system", sa = "ebs-csi-controller-sa" }
      alb = { enabled = var.phase1.alb, namespace = "kube-system", sa = "aws-load-balancer-controller" }
      dns = { enabled = var.phase1.external_dns, namespace = "kube-system", sa = "external-dns" }
      app = { enabled = var.phase1.runtime, namespace = "insta-help", sa = "runtime" }
    } : key => binding if binding.enabled
  }
}
resource "aws_iam_role" "phase1_pod" {
  for_each = local.phase1_bindings
  name     = "${local.name}-${each.key}-pod"
  tags     = local.tags
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Condition = { StringEquals = {
        "aws:RequestTag/eks-cluster-arn"            = module.eks.cluster_arn
        "aws:RequestTag/kubernetes-namespace"       = each.value.namespace
        "aws:RequestTag/kubernetes-service-account" = each.value.sa
      } }
    }]
  })
}
resource "aws_eks_pod_identity_association" "phase1" {
  for_each        = local.phase1_bindings
  cluster_name    = module.eks.cluster_name
  namespace       = each.value.namespace
  service_account = each.value.sa
  role_arn        = aws_iam_role.phase1_pod[each.key].arn
  tags            = local.tags
  depends_on      = [module.eks, aws_iam_role_policy_attachment.phase1_ebs, aws_iam_role_policy_attachment.phase1_alb, aws_iam_role_policy.phase1_runtime, aws_iam_role_policy.phase1_dns]
}
output "phase1_pod_roles" {
  value = { for key, role in aws_iam_role.phase1_pod : key => role.arn }
}
