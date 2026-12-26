# Only the controller policy is vendored. The controller itself belongs in GitOps.
resource "aws_iam_policy" "phase1_alb" {
  count  = var.phase1.alb ? 1 : 0
  name   = "${local.name}-alb"
  policy = file("${path.module}/policies/alb-v3.6.3.json")
  tags   = local.tags
}
resource "aws_iam_role_policy_attachment" "phase1_alb" {
  count      = var.phase1.alb ? 1 : 0
  role       = aws_iam_role.phase1_pod["alb"].name
  policy_arn = aws_iam_policy.phase1_alb[0].arn
}
resource "aws_iam_role_policy_attachment" "phase1_ebs" {
  count      = var.phase1.ebs ? 1 : 0
  role       = aws_iam_role.phase1_pod["ebs"].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicyV2"
}
resource "aws_iam_role_policy" "phase1_runtime" {
  count = var.phase1.runtime ? 1 : 0
  name  = "read-application-secret"
  role  = aws_iam_role.phase1_pod["app"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      Resource = aws_secretsmanager_secret.application.arn
    }]
  })
}
resource "aws_iam_role_policy" "phase1_dns" {
  count = var.phase1.external_dns ? 1 : 0
  name  = "manage-application-records"
  role  = aws_iam_role.phase1_pod["dns"].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["route53:ListHostedZones", "route53:ListHostedZonesByName", "route53:ListTagsForResources"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ListResourceRecordSets", "route53:ListTagsForResource"]
        Resource = "arn:aws:route53:::hostedzone/${data.aws_route53_zone.phase1[0].zone_id}"
      },
      {
        Effect   = "Allow"
        Action   = ["route53:ChangeResourceRecordSets"]
        Resource = "arn:aws:route53:::hostedzone/${data.aws_route53_zone.phase1[0].zone_id}"
        Condition = {
          "ForAllValues:StringLike" = {
            "route53:ChangeResourceRecordSetsNormalizedRecordNames" = [var.phase1.domain, "*.${var.phase1.domain}"]
          }
          "ForAllValues:StringEquals" = {
            "route53:ChangeResourceRecordSetsRecordTypes" = ["A", "AAAA", "TXT"]
          }
        }
      }
    ]
  })
}
