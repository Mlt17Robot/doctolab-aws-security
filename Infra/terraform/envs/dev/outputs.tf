output "vpc_id" {
  description = "ID du VPC"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Subnets publics"
  value       = module.network.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Subnets privés pour l'application"
  value       = module.network.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Subnets privés pour la base de données"
  value       = module.network.private_db_subnet_ids
}

output "sg_alb_id" { value = module.network.sg_alb_id }
output "sg_app_id" { value = module.network.sg_app_id }
output "sg_db_id" { value = module.network.sg_db_id }
