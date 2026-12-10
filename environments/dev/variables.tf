variable "admin_cidr" {
  type = string
  description = "Your public IPv4 address with /32, for EKS API access"
  validation {
    condition = can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32")
    error_message = "Supply a single IPv4 address with /32."
  }
}
variable "cluster_version" {
  type = string
  description = "Choose an EKS Kubernetes version in standard support in your region."
}
