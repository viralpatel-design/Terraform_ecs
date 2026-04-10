###############################################################
# ECS Service Module – Variables
###############################################################

variable "service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "cluster_arn" {
  description = "ARN of the ECS cluster to deploy this service into"
  type        = string
}

variable "task_definition_arn" {
  description = "Full ARN (with revision) of the ECS task definition"
  type        = string
}

variable "capacity_provider_name" {
  description = "Name of the ECS capacity provider (output from ecs_cluster module). Do NOT use the ASG name here."
  type        = string
}

variable "desired_count" {
  description = "Desired number of running task instances"
  type        = number
  default     = 2
}


variable "deployment_minimum_healthy_percent" {
  description = "Lower bound on tasks kept running during deployment (percentage)"
  type        = number
  default     = 50
}

variable "deployment_maximum_percent" {
  description = "Upper bound on tasks allowed during deployment (percentage)"
  type        = number
  default     = 200
}

# -------------------------------------------------------------
# ALB integration
# -------------------------------------------------------------
variable "alb_target_group_arn" {
  description = "ARN of the existing ALB target group to register tasks into"
  type        = string
}

variable "container_name" {
  description = "Name of the container to bind to the ALB target group (must match task definition)"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on (must match task definition)"
  type        = number
}

