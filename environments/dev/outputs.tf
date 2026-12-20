output "cluster_name" { value = module.eks.cluster_name }
output "vpc_id" { value = module.vpc.vpc_id }
output "database_host" { value = aws_db_instance.postgres.address }
output "database_master_secret_arn" { value = aws_db_instance.postgres.master_user_secret[0].secret_arn }
output "application_secret_arn" { value = aws_secretsmanager_secret.application.arn }
