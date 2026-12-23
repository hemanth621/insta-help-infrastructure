# Lookup existing hosted zone

data "aws_route53_zone" "phase1" {
  count   = var.phase1.certificate || var.phase1.external_dns ? 1 : 0
  zone_id = var.phase1.zone_id

  lifecycle {
    postcondition {
      condition     = !self.private_zone && trimsuffix(self.name, ".") == var.phase1.domain
      error_message = "Use the public Route 53 hosted zone for hemant-h.shop."
    }
  }
}

# ACM DNS validation record

resource "aws_route53_record" "phase1_validation" {
  count           = var.phase1.certificate ? 1 : 0
  zone_id         = data.aws_route53_zone.phase1[0].zone_id
  name            = one(aws_acm_certificate.phase1[0].domain_validation_options).resource_record_name
  type            = "CNAME"
  records         = [one(aws_acm_certificate.phase1[0].domain_validation_options).resource_record_value]
  ttl             = 300
  allow_overwrite = false
}

# Create Route53 Public Hosted Zone

resource "aws_route53_zone" "insta_help" {
  name = var.phase1.domain

  tags = local.tags
}

# Hosted Zone ID

output "route53_zone_id" {
  value = aws_route53_zone.insta_help.zone_id
}

# Nameservers

output "route53_nameservers" {
  value = aws_route53_zone.insta_help.name_servers
}
