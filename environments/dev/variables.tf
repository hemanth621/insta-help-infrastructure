variable "admin_cidr" {
  type        = string
  description = "CIDR allowed to reach the EKS API endpoint"
  default     = "0.0.0.0/0"
  validation {
    condition     = can(cidrnetmask(var.admin_cidr))
    error_message = "Supply a valid IPv4 CIDR."
  }
}

variable "cluster_version" {
  type        = string
  description = "EKS Kubernetes version"
  default     = "1.32"
}
