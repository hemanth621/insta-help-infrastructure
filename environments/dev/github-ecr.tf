# Reuse the existing GitHub Actions OIDC provider
data "aws_iam_openid_connect_provider" "github_ecr" {
  url = "https://token.actions.githubusercontent.com"
}

# IAM Role for the application GitHub Actions pipeline
resource "aws_iam_role" "github_ecr" {
  count = var.phase1.ecr ? 1 : 0

  name = "insta-help-dev-github-ecr"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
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
              "repo:hemanth621/insta-help-application:ref:refs/heads/main",
              "repo:hemanth621@*/insta-help-application@*:ref:refs/heads/main"
            ]
          }
        }
      }
    ]
  })

  tags = local.tags
}

# IAM permissions for ECR image publishing
resource "aws_iam_role_policy" "github_ecr" {
  count = var.phase1.ecr ? 1 : 0

  name = "insta-help-dev-github-ecr-policy"
  role = aws_iam_role.github_ecr[0].id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ECRAuthentication"
        Effect = "Allow"

        Action = [
          "ecr:GetAuthorizationToken"
        ]

        Resource = "*"
      },

      {
        Sid    = "PushAndVerifyApplicationImages"
        Effect = "Allow"

        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:BatchGetImage",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecr:DescribeImages",
          "ecr:DescribeRepositories"
        ]

        Resource = [
          for repo in aws_ecr_repository.service : repo.arn
        ]
      }
    ]
  })
}

# Output for GitHub Actions repository variables
output "github_ecr_role_arn" {
  description = "IAM role ARN for GitHub Actions ECR publishing"
  value       = try(aws_iam_role.github_ecr[0].arn, null)
}
