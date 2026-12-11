locals { name = "insta-help-dev" }
module "vpc" {
  source = "../../modules/vpc"
  name = local.name
}
module "iam" {
  source = "../../modules/iam"
  name = local.name
}
module "eks" {
  source = "../../modules/eks"
  name = "${local.name}-eks"
  role_arn = module.iam.cluster_role_arn
  subnets = module.vpc.private_subnets
  kubernetes_version = var.cluster_version
  admin_cidr = var.admin_cidr
  depends_on = [module.iam, module.vpc]
}
module "nodegroup" {
  source = "../../modules/nodegroup"
  cluster = module.eks.name
  role_arn = module.iam.node_role_arn
  subnets = module.vpc.private_subnets
  depends_on = [module.iam, module.vpc]
  }
module "security_groups" {
  source = "../../modules/security-groups"
  name = local.name
  vpc_id = module.vpc.vpc_id
  eks_sg = module.eks.security_group_id
}
module "rds" {
  source = "../../modules/rds"
  name = local.name
  subnets = module.vpc.database_subnets
  sg = module.security_groups.database_sg
}
module "secrets_manager" {
  source = "../../modules/secrets-manager"
  name = local.name
}
module "eks_addons" {
  source = "../../modules/eks-addons"
  cluster = module.eks.name
  depends_on = [module.nodegroup]
}
