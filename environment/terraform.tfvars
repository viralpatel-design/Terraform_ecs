###############################################################
# terraform.tfvars – fill in your actual values
###############################################################

aws_region   = "us-east-1"
project_name = "my-app"
environment  = "dev"

# Existing resources
vpc_id                     = "vpc-0abc123def456"
existing_asg_name          = "my-existing-asg"
existing_alb_name          = "my-existing-alb"
existing_target_group_name = "my-existing-tg"

# Container
container_name  = "app"
container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app:latest"
container_port  = 80

environment_variables = [
  { name = "APP_ENV", value = "dev" },
  { name = "PORT",    value = "80"  }
]

# Task sizing
task_cpu    = 512
task_memory = 1024

# Service scaling
desired_count            = 2
autoscaling_min_capacity = 1
autoscaling_max_capacity = 10
target_capacity_percent  = 80




iam_roles = {

  ecs_execution_role = {

    name = "myapp-dev-ecs-execution-role"

    trust_policy_permissions = {
      ecs = {
        actions = ["sts:AssumeRole"]

        principals = [
          {
            type        = "Service"
            identifiers = ["ecs-tasks.amazonaws.com"]
          }
        ]
      }
    }

    policies = {
      execution ="arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    }

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

# ------------------------------------
# ECS Task Role
# ------------------------------------

  ecs_task_role = {

    name = "myapp-dev-ecs-task-role"

    trust_policy_permissions = {
      ecs = {
        actions = ["sts:AssumeRole"]

        principals = [
          {
            type        = "Service"
            identifiers = ["ecs-tasks.amazonaws.com"]
          }
        ]
      }
    }

    tags = {
      Environment = "dev"
      Project     = "myapp"
    }
  }

}