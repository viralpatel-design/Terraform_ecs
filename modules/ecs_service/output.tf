
output "service_id" {
  description = "ID of the ECS service"
  value       = aws_ecs_service.this.id
}

output "service_name" {
  description = "Name of the ECS service"
  value       = aws_ecs_service.this.name
}


output "service_cluster" {
  description = "ARN of the cluster the service belongs to"
  value       = aws_ecs_service.this.cluster
}
