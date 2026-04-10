###############################################################
# ECS Task Module – Variables
###############################################################

variable "family" {
  description = "Family name for the task definition (used as a prefix for revisions)"
  type        = string
}

variable "cpu" {
  description = "CPU units for the task (1 vCPU = 1024 units). For EC2 launch type this is a soft limit."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Memory in MiB for the task. For EC2 launch type this is a hard limit."
  type        = number
  default     = 1024
}

variable "network_mode" {
  description = "Docker networking mode: bridge | host | awsvpc | none. Use 'bridge' for EC2 + ALB with dynamic port mapping."
  type        = string
  default     = "bridge"

  validation {
    condition     = contains(["bridge", "host", "awsvpc", "none"], var.network_mode)
    error_message = "network_mode must be one of: bridge, host, awsvpc, none."
  }
}

variable "task_execution_role_arn" {
  description = "ARN of the IAM role used by the ECS agent to pull images and write logs"
  type        = string
}

variable "task_role_arn" {
  description = "ARN of the IAM role assumed by the running container at runtime"
  type        = string
}

variable "container_name" {
  description = "Name of the primary container in the task definition"
  type        = string
}

variable "container_image" {
  description = "Docker image URI (e.g. 123456789.dkr.ecr.us-east-1.amazonaws.com/my-app:latest)"
  type        = string
}

variable "container_port" {
  description = "Port the container listens on"
  type        = number
  default     = 80
}

variable "host_port" {
  description = "Host port for port mapping. Set to 0 for dynamic port mapping (recommended with ALB)."
  type        = number
  default     = 0
}

variable "environment_variables" {
  description = "List of environment variable maps to inject into the container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "log_group_name" {
  description = "CloudWatch Log Group name for container logs"
  type        = string
}


variable "tags" {
  description = "Tags to apply to the task definition"
  type        = map(string)
  default     = {}
}

variable "requires_compatibilities" {
  description = "Launch types supported by the task (EC2, FARGATE, EXTERNAL)"
  type        = list(string)
  default     = ["EC2"]

validation {
    condition = alltrue([
      for v in var.requires_compatibilities :
      contains(["EC2", "FARGATE", "EXTERNAL"], v)
    ])
    error_message = "requires_compatibilities must contain only EC2, FARGATE, or EXTERNAL."
  }
}