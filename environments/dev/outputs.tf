output "cluster_name" { value = module.eks.name }
output "vpc_id" { value = module.vpc.vpc_id }
output "database_host" { value = module.rds.host }
output "database_master_secret_arn" { value = module.rds.master_secret_arn }
output "application_secret_arn" { value = module.secrets_manager.arn }
