resource "helm_release" "secrets_csi" {
  name       = "secrets-store-csi-driver"
  repository = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart      = "secrets-store-csi-driver"
  version    = "1.6.2"
  namespace  = "kube-system"
  atomic     = true
  wait       = true
  timeout    = 600

  values = [yamlencode({
    fullnameOverride = "secrets-store-csi-driver"
    syncSecret       = { enabled = true }
    tokenRequests = [
      { audience = "sts.amazonaws.com" },
      { audience = "pods.eks.amazonaws.com" }
    ]
  })]

  depends_on = [module.eks]
}
