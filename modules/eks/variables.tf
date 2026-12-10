variable "name" { type = string }
variable "role_arn" { type = string }
variable "subnets" { type = list(string) }
variable "kubernetes_version" { type = string }
variable "admin_cidr" { type = string }
