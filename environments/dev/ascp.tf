resource "helm_release" "ascp" {
  name       = "secrets-provider-aws"
  repository = "https://aws.github.io/secrets-store-csi-driver-provider-aws"
  chart      = "secrets-store-csi-driver-provider-aws"
  version    = "4.0.0"
  namespace  = "kube-system"
  atomic     = true
  wait       = true
  timeout    = 600

  # The driver has its own release. Never install a second copy.
  values = [yamlencode({
    fullnameOverride         = "secrets-provider-aws"
    awsRegion                = var.region
    secrets-store-csi-driver = { install = false }
  })]

  depends_on = [helm_release.secrets_csi]
}
