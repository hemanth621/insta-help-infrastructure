# GitOps checks release tags without pulling or publishing image layers.
resource "aws_iam_role" "gitops_ecr_read" {
  count = var.phase1.ecr ? 1 : 0
  name  = "insta-help-dev-gitops-ecr-read"
  tags  = local.tags

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = data.aws_iam_openid_connect_provider.github_ecr.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }
        StringLike = {
          "token.actions.githubusercontent.com:sub" = [
            "repo:hemanth621/insta-help-gitops:ref:refs/heads/main",
            "repo:hemanth621@*/insta-help-gitops@*:ref:refs/heads/main"
          ]
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "gitops_ecr_read" {
  count = var.phase1.ecr ? 1 : 0
  name  = "describe-insta-help-images"
  role  = aws_iam_role.gitops_ecr_read[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "ecr:DescribeImages"
      Resource = [for repo in aws_ecr_repository.service : repo.arn]
    }]
  })
}

output "gitops_ecr_read_role_arn" {
  description = "Set AWS_ECR_READ_ROLE_ARN in the GitOps repository after apply."
  value       = one(aws_iam_role.gitops_ecr_read[*].arn)
}
