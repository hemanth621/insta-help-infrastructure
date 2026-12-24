resource "helm_release" "aws_load_balancer_controller" {
  count = var.phase1.alb ? 1 : 0

  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.6.3"
  namespace  = "kube-system"

  atomic          = true
  cleanup_on_fail = true
  wait            = true
  timeout         = 600

  values = [
    yamlencode({
      clusterName = module.eks.cluster_name
      region      = var.region
      vpcId       = module.vpc.vpc_id

      serviceAccount = {
        create = true
        name   = "aws-load-balancer-controller"
      }

      replicaCount = 2
    })
  ]

  depends_on = [
    module.eks,
    aws_eks_pod_identity_association.phase1,
    aws_iam_role_policy_attachment.phase1_alb
  ]
}
