resource "helm_release" "external_dns" {
  count = var.phase1.external_dns ? 1 : 0

  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  version    = "1.24.0"
  namespace  = "kube-system"
  atomic     = true
  wait       = true
  timeout    = 600

  values = [yamlencode({
    fullnameOverride = "external-dns"
    provider         = { name = "aws" }
    serviceAccount   = { create = true, name = local.phase1_bindings["dns"].sa }
    env              = [{ name = "AWS_REGION", value = var.region }]
    sources          = ["ingress"]
    policy           = "upsert-only"
    registry         = "txt"
    txtOwnerId       = module.eks.cluster_name
    domainFilters    = [var.phase1.domain]
    extraArgs = {
      zone-id-filter = data.aws_route53_zone.phase1[0].zone_id
      aws-zone-type  = "public"
    }
  })]

  depends_on = [module.eks, aws_eks_pod_identity_association.phase1, aws_iam_role_policy.phase1_dns]
}
