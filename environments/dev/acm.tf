resource "aws_acm_certificate" "phase1" {
  count             = var.phase1.certificate ? 1 : 0
  domain_name       = var.phase1.domain
  validation_method = "DNS"
  tags              = local.tags
  lifecycle { create_before_destroy = true }
}
resource "aws_acm_certificate_validation" "phase1" {
  count                   = var.phase1.certificate ? 1 : 0
  certificate_arn         = aws_acm_certificate.phase1[0].arn
  validation_record_fqdns = [aws_route53_record.phase1_validation[0].fqdn]
  timeouts { create = "45m" }
}
output "phase1_certificate_arn" {
  value = one(aws_acm_certificate_validation.phase1[*].certificate_arn)
}
