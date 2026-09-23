output "fargate_cluster_name" {
  value = module.fargate_cluster.fargate_cluster_name
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.subnets.private_subnet_id
}

output "public_subnet_ids" {
  value = module.subnets.public_subnet_id
}
