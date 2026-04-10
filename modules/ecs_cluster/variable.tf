###############################################################
# ECS Cluster Module – Variables
###############################################################

variable "cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "asg_arn" {
  description = "ARN of the existing Auto Scaling Group to use as capacity provider"
  type        = string
}

variable "target_capacity_percent" {
  description = "Target utilisation percentage for ECS managed scaling (e.g. 80 keeps 20% headroom)"
  type        = number
  default     = 80
}

variable "min_scaling_step_size" {
  description = "Minimum number of instances to scale in/out at once"
  type        = number
  default     = 1
}

variable "max_scaling_step_size" {
  description = "Maximum number of instances to scale in/out at once"
  type        = number
  default     = 10
}

variable "instance_warmup_period" {
  description = "Seconds to wait after a new instance comes into service before considering it available"
  type        = number
  default     = 300
}

variable "container_insights" {
  description = "Enable CloudWatch Container Insights for the cluster"
  type        = string
  default     = "enabled"

  validation {
    condition     = contains(["enabled", "disabled"], var.container_insights)
    error_message = "container_insights must be 'enabled' or 'disabled'."
  }
}

variable "tags" {
  description = "Tags to apply to all resources in this module"
  type        = map(string)
  default     = {}
}