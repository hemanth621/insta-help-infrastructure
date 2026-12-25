resource "aws_eks_node_group" "this" {
  cluster_name    = var.cluster
  node_group_name = "general"
  node_role_arn   = var.role_arn
  subnet_ids      = var.subnets
  instance_types  = ["t3.micro"]
  ami_type        = "AL2023_x86_64_STANDARD"
  disk_size       = 30
  scaling_config {
    min_size     = 2
    max_size     = 4
    desired_size = 2
  }
  update_config { max_unavailable = 1 }
  lifecycle { ignore_changes = [scaling_config[0].desired_size] }
}
