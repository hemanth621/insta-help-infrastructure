resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.13"
  namespace        = "argocd"
  create_namespace = true
  atomic           = true
  wait             = true
  wait_for_jobs    = true
  timeout          = 900

  # Keep the API private. Bootstrap of the private application repo is separate.
  values = [yamlencode({
    fullnameOverride = "argocd"
    server = {
      service = { type = "ClusterIP" }
      ingress = { enabled = false }
    }
  })]

  depends_on = [module.eks, helm_release.ascp, helm_release.external_dns, helm_release.aws_load_balancer_controller]
}
