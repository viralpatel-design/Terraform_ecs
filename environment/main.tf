
# ----- Existing VPC ----------------------------------------
data "aws_vpc" "existing" {
  id = var.vpc_id
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing.id]
  }
}

data "aws_autoscaling_group" "existing" {
  name = var.existing_asg_name
}

data "aws_lb" "existing" {
  name = var.existing_alb_name
}

data "aws_lb_target_group" "existing" {
  name = var.existing_target_group_name
}

# ----- Existing ALB Listener (optional – for rule creation) -
data "aws_lb_listener" "http" {
  load_balancer_arn = data.aws_lb.existing.arn
  port              = 80
}

###############################################################
# MODULE: IAM Roles
# Creates task execution role + task runtime role
###############################################################

module "iam_roles" {

  source = "../modules/iam_role"

  iam_roles = var.iam_roles
}



###############################################################
# MODULE: ECS Cluster
# Creates the cluster + wraps the existing ASG as a CP
###############################################################

module "ecs_cluster" {
  source = "../modules/ecs_cluster"
  cluster_name            = "${var.project_name}-cluster"
  asg_arn                 = data.aws_autoscaling_group.existing.arn
  container_insights      = "var.container_insights"
}

###############################################################
# MODULE: ECS Task Definition
###############################################################

module "ecs_task" {
  source = "../modules/ecs_task.tf"
  family          = "${var.project_name}-task"
  container_name  = var.container_name
  container_image = var.container_image
  container_port  = var.container_port
  host_port       = 0 
  cpu          = var.task_cpu
  memory       = var.task_memory
  requires_compatibilities = ["EC2"]
  task_execution_role_arn = module.iam_role.task_execution_role_arn
  task_role_arn           = module.iam_role.task_role_arn
  environment_variables = var.environment_variables
  log_group_name = "/ecs/${var.project_name}"
}

module "ecs_service" {
  source = "../modules/ecs_service"

  service_name        = "${var.project_name}-service"
  cluster_arn         = module.ecs_cluster.cluster_arn
  task_definition_arn = module.ecs_task.task_definition_arn
  capacity_provider_name = module.ecs_cluster.capacity_provider_name
  desired_count = var.desired_count
  alb_target_group_arn = data.aws_lb_target_group.existing.arn
  container_name       = module.ecs_task.container_name
  container_port       = module.ecs_task.container_port
}