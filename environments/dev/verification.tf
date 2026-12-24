# Keep the checks in sync with the same feature gates used by the releases.
output "platform_verification" {
  description = "Expected dev add-ons and Pod Identity bindings for post-apply checks."
  value = {
    cluster = module.eks.cluster_name
    region  = var.region
    alb     = var.phase1.alb
    dns     = var.phase1.external_dns
    associations = {
      for key, binding in aws_eks_pod_identity_association.phase1 : key => {
        namespace = binding.namespace
        account   = binding.service_account
        role      = binding.role_arn
      }
    }
  }
}
