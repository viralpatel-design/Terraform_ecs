###############################################################
# ECS Cluster Module – Outputs
###############################################################

output "cluster_id" {
  description = "ID of the ECS cluster"
  value       = aws_ecs_cluster.this.id
}

output "cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.this.arn
}

output "cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.this.name
}

output "capacity_provider_name" {
  description = "Name of the ECS capacity provider (use this in services, not the ASG name)"
  value       = aws_ecs_capacity_provider.this.name
}

output "capacity_provider_arn" {
  description = "ARN of the ECS capacity provider"
  value       = aws_ecs_capacity_provider.this.arn
}