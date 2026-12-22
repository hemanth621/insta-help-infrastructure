# Phase 1 settings live in phase1.auto.tfvars.json. Commit only non-secret settings.
variable "phase1" {
  description = "Dev platform features. Disabling a previously enabled feature plans its removal."
  type = object({
    ecr             = optional(bool, false)
    ebs             = optional(bool, false)
    metrics         = optional(bool, false)
    alb             = optional(bool, false)
    runtime         = optional(bool, false)
    external_dns    = optional(bool, false)
    certificate     = optional(bool, false)
    zone_id         = optional(string, "")
    domain          = optional(string, "hemant-h.shop")
    ebs_version     = optional(string)
    metrics_version = optional(string)
  })
  default = {}
  validation {
    condition     = !(var.phase1.external_dns || var.phase1.certificate) || can(regex("^Z[A-Z0-9]+$", var.phase1.zone_id))
    error_message = "Set zone_id to the bare public hosted zone ID before enabling DNS or ACM."
  }
  validation {
    condition     = var.phase1.domain == "hemant-h.shop"
    error_message = "This dev stack is scoped to hemant-h.shop."
  }
}

locals {
  phase1_services = toset([
    "auth", "customer", "partner", "catalog", "booking", "matching",
    "tracking", "payment", "notification", "review", "gateway"
  ])
}
resource "aws_ecr_repository" "service" {
  for_each             = var.phase1.ecr ? local.phase1_services : toset([])
  name                 = "insta-help/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false
  encryption_configuration { encryption_type = "AES256" }
  image_scanning_configuration { scan_on_push = true }
  tags = local.tags
  lifecycle { prevent_destroy = false }
}
resource "aws_ecr_lifecycle_policy" "untagged" {
  for_each   = aws_ecr_repository.service
  repository = each.value.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Expire untagged images after 14 days"
      selection = {
        tagStatus   = "untagged"
        countType   = "sinceImagePushed"
        countUnit   = "days"
        countNumber = 14
      }
      action = { type = "expire" }
    }]
  })
}
output "phase1_ecr_urls" {
  value = { for service, repo in aws_ecr_repository.service : service => repo.repository_url }
}
