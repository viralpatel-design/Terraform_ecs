###############################################################
# ECS Task Module – ecs_task.tf
#
# Creates:
#   1. CloudWatch Log Group  – stores container stdout/stderr
#   2. ECS Task Definition   – defines the container spec
###############################################################

# -------------------------------------------------------------
# CloudWatch Log Group
# -------------------------------------------------------------
resource "aws_cloudwatch_log_group" "this" {
  name              = var.log_group_name
  retention_in_days = 30

  tags = merge(var.tags, {
    Name = var.log_group_name
  })
}

# -------------------------------------------------------------
# ECS Task Definition
# -------------------------------------------------------------
resource "aws_ecs_task_definition" "this" {
  family                   = var.family
  requires_compatibilities = var.requires_compatibilities
  network_mode             = var.network_mode

  # For EC2 launch type these are soft/hard limits on the container,
  # not the task-level Fargate CPU/memory reservation.
  cpu    = var.cpu
  memory = var.memory

  execution_role_arn = var.task_execution_role_arn
  task_role_arn      = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = var.container_image
      cpu       = var.cpu
      memory    = var.memory
      essential = true

      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.host_port   # 0 = dynamic port mapping (ALB)
          protocol      = "tcp"
        }
      ]

      environment = var.environment_variables

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.this.name
          "awslogs-stream-prefix" = var.container_name
        }
      }
    }
  ])

  tags = merge(var.tags, {
    Name = var.family
  })
}