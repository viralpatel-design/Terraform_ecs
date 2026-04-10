###############################################################
# ECS Cluster Module – ecs_cluster.tf
#
# Creates:
#   1. aws_ecs_capacity_provider  – wraps the existing ASG
#   2. aws_ecs_cluster            – the ECS cluster itself
#   3. aws_ecs_cluster_capacity_providers – attaches CP to cluster
#
# NOTE: capacity_providers only accepts:
#   - "FARGATE" / "FARGATE_SPOT"  (built-in, no resource needed)
#   - aws_ecs_capacity_provider.name  (must be created first for ASG)
###############################################################



resource "aws_autoscaling_group_tag" "ecs_managed" {
  autoscaling_group_name = split(":", var.asg_arn)[length(split(":", var.asg_arn)) - 1]

  tag {
    key                 = "AmazonECSManaged"
    value               = "true"
    propagate_at_launch = true
  }
}

# -------------------------------------------------------------
# ECS Capacity Provider
# Wraps the existing ASG – its .name is what goes into
# capacity_providers, NOT the ASG name/ARN directly
# -------------------------------------------------------------
resource "aws_ecs_capacity_provider" "this" {
  name = "${var.cluster_name}-cp"

  auto_scaling_group_provider {
    auto_scaling_group_arn         = var.asg_arn
    managed_termination_protection = "ENABLED"

    managed_scaling {
      status                    = "ENABLED"
      target_capacity           = var.target_capacity_percent
      minimum_scaling_step_size = var.min_scaling_step_size
      maximum_scaling_step_size = var.max_scaling_step_size
      instance_warmup_period    = var.instance_warmup_period
    }
  }

  tags = var.tags

  depends_on = [aws_autoscaling_group_tag.ecs_managed]
}

# -------------------------------------------------------------
# ECS Cluster
# -------------------------------------------------------------
resource "aws_ecs_cluster" "this" {
  name = var.cluster_name

  setting {
    name  = "containerInsights"
    value = var.container_insights
  }

  tags = merge(var.tags, {
    Name = var.cluster_name
  })
}

# -------------------------------------------------------------
# Attach the capacity provider to the cluster
# -------------------------------------------------------------
resource "aws_ecs_cluster_capacity_providers" "this" {
  cluster_name = aws_ecs_cluster.this.name

  capacity_providers = [
    aws_ecs_capacity_provider.this.name, # EC2 via existing ASG
  ]

  default_capacity_provider_strategy {
    capacity_provider = aws_ecs_capacity_provider.this.name
    base              = 1
    weight            = 100
  }
}

