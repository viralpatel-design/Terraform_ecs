###############################################################
# Root Variables
###############################################################

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short name used as a prefix for all resources"
  type        = string
  # Example: "my-app"
}

variable "environment" {
  description = "Deployment environment (dev / staging / prod)"
  type        = string
  default     = "dev"
}

# -------------------------------------------------------------
# Existing resource references
# -------------------------------------------------------------

variable "vpc_id" {
  description = "ID of the existing VPC"
  type        = string
  # Example: "vpc-0abc123"
}

variable "existing_asg_name" {
  description = "Name of the existing Auto Scaling Group"
  type        = string
  # Example: "my-existing-asg"
}

variable "existing_alb_name" {
  description = "Name of the existing Application Load Balancer"
  type        = string
  # Example: "my-existing-alb"
}

variable "existing_target_group_name" {
  description = "Name of the existing ALB Target Group to register ECS tasks into"
  type        = string
  # Example: "my-existing-tg"
}

# -------------------------------------------------------------
# Container configuration
# -------------------------------------------------------------

variable "container_name" {
  description = "Name for the container within the task definition"
  type        = string
  default     = "app"
}

variable "container_image" {
  description = "Docker image URI to run"
  type        = string
  # Example: "123456789.dkr.ecr.us-east-1.amazonaws.com/my-app:latest"
}

variable "container_port" {
  description = "Port the container exposes"
  type        = number
  default     = 80
}

variable "environment_variables" {
  description = "Environment variables to inject into the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

# -------------------------------------------------------------
# Task sizing
# -------------------------------------------------------------

variable "task_cpu" {
  description = "CPU units for the task (1 vCPU = 1024)"
  type        = number
  default     = 512
}

variable "task_memory" {
  description = "Memory in MiB for the task"
  type        = number
  default     = 1024
}

# -------------------------------------------------------------
# Service scaling
# -------------------------------------------------------------

variable "desired_count" {
  description = "Initial number of task instances"
  type        = number
  default     = 2
}

variable "autoscaling_min_capacity" {
  description = "Minimum tasks for auto scaling"
  type        = number
  default     = 1
}

variable "autoscaling_max_capacity" {
  description = "Maximum tasks for auto scaling"
  type        = number
  default     = 10
}

variable "target_capacity_percent" {
  description = "Target ASG utilisation % for ECS managed scaling"
  type        = number
  default     = 80
}


# ---------------------------------------------------------------
# Common
# ---------------------------------------------------------------
variable "iam_roles" {
  description = "Map of IAM role definitions — supports multiple roles, optional conditions, any number of policies"
  type = map(object({

    # ---- Role Name ----
    name = string

    # ---- Trust Policy ----
    trust_policy_permissions = map(object({
      actions = list(string)
      principals = list(object({
        type        = string
        identifiers = list(string)
      }))
      # condition is fully optional — omit it or pass empty list []
      condition = optional(list(object({
        test     = string
        variable = string
        values   = list(string)
      })), [])
    }))

    # ---- Policies — add any number of policies ----
    # key = friendly name, value = policy ARN
    policies = optional(map(string), {})

    # ---- Tags are optional ----
    tags = optional(map(string), {})
  }))
  default = {}
}
