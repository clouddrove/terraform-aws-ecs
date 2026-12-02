locals {
  ec2_enabled     = var.enabled && var.ec2_service_enabled ? true : false
  fargate_enabled = var.enabled && var.fargate_service_enabled ? true : false

  # The ALB is only needed when at least one service is created.
  lb_enabled = var.lb_enabled && (local.ec2_enabled || local.fargate_enabled)

  # The ECS service IAM role is only used for EC2 services in bridge mode.
  ecs_lb_role_enabled = local.ec2_enabled && local.lb_enabled && var.network_mode == "bridge"

  service_security_groups = length(var.service_security_group_ids) > 0 ? var.service_security_group_ids : null
}

##-----------------------------------------------------------------------------
## Labels module called that will be used for naming and tags.
##-----------------------------------------------------------------------------
module "labels" {
  source  = "clouddrove/labels/aws"
  version = "1.3.1"

  name        = var.name
  repository  = var.repository
  environment = var.environment
  managedby   = var.managedby
  delimiter   = var.delimiter
  attributes  = compact(concat(var.attributes, ["service"]))
  label_order = var.label_order
  extra_tags  = var.extra_tags
}

##-----------------------------------------------------
## When your trusted identities assume IAM roles, they are granted only the permissions scoped by those IAM roles.
##-----------------------------------------------------
module "iam-role-ecs" {
  source  = "clouddrove/iam-role/aws"
  version = "1.4.0"

  name               = format("%s-lb", var.name)
  environment        = var.environment
  label_order        = var.label_order
  enabled            = local.ecs_lb_role_enabled
  assume_role_policy = data.aws_iam_policy_document.assume_role_ecs.json

  policy_enabled = true
  policy_arn     = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceRole"
}

data "aws_iam_policy_document" "assume_role_ecs" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs.amazonaws.com"]
    }
  }
}


##-----------------------------------------------------
## Application Load Balancer (ALB) is a fully managed layer 7 load balancing service that load balances incoming traffic across multiple targets, such as Amazon EC2 instances.
##-----------------------------------------------------
module "lb" {
  source  = "clouddrove/alb/aws"
  version = "2.0.1"

  name                       = var.lb_name
  load_balancer_type         = "application"
  enable                     = local.lb_enabled
  enable_security_group      = local.lb_enabled
  sg_ids                     = var.lb_security_group_ids
  allowed_ip                 = var.lb_allowed_cidrs
  allowed_ports              = var.lb_allowed_ports
  internal                   = var.lb_internal
  enable_deletion_protection = var.lb_enable_deletion_protection
  with_target_group          = true
  https_enabled              = var.lb_https_enabled
  http_enabled               = var.lb_http_enabled
  ssl_policy                 = var.lb_ssl_policy
  subnets                    = var.lb_subnet
  target_id                  = []
  vpc_id                     = var.vpc_id
  listener_certificate_arn   = var.listener_certificate_arn

  https_port        = 443
  listener_type     = "forward"
  target_group_port = 80
  target_groups = [
    {
      backend_protocol     = "HTTP"
      backend_port         = 80
      target_type          = var.target_type
      deregistration_delay = 300
      health_check = {
        enabled             = true
        interval            = 30
        path                = var.health_check_path
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 10
        protocol            = "HTTP"
        matcher             = var.health_check_matcher
      }
    }
  ]
}

##-----------------------------------------------------
## aws_ecs_service. An Amazon ECS service allows you to run and maintain a specified number of instances of a task definition simultaneously in an Amazon ECS cluster.
##-----------------------------------------------------
resource "aws_ecs_service" "ec2" {
  count                              = local.ec2_enabled ? 1 : 0
  name                               = module.labels.id
  cluster                            = var.ec2_cluster_name
  deployment_maximum_percent         = var.deployment_maximum_percent
  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent
  desired_count                      = var.desired_count
  enable_ecs_managed_tags            = var.enable_ecs_managed_tags
  health_check_grace_period_seconds  = local.lb_enabled ? var.health_check_grace_period_seconds : null
  enable_execute_command             = var.enable_execute_command
  force_new_deployment               = var.force_new_deployment
  wait_for_steady_state              = var.wait_for_steady_state
  launch_type                        = "EC2"
  iam_role                           = local.ecs_lb_role_enabled ? module.iam-role-ecs.arn : null
  propagate_tags                     = var.propagate_tags
  scheduling_strategy                = var.scheduling_strategy
  task_definition                    = var.ec2_task_definition
  tags                               = module.labels.tags
  deployment_controller {
    type = var.type
  }

  dynamic "load_balancer" {
    for_each = local.lb_enabled ? [1] : []
    content {
      target_group_arn = module.lb.main_target_group_arn
      container_name   = var.container_name
      container_port   = var.container_port
    }
  }

  dynamic "deployment_circuit_breaker" {
    for_each = var.deployment_circuit_breaker_enabled ? [1] : []
    content {
      enable   = true
      rollback = var.deployment_circuit_breaker_rollback
    }
  }
  dynamic "network_configuration" {
    for_each = var.ec2_awsvpc_enabled ? [1] : []
    content {
      subnets          = var.subnets
      security_groups  = local.service_security_groups
      assign_public_ip = var.assign_public_ip
    }
  }
  depends_on = [
    module.iam-role-ecs,
    module.lb
  ]
}

##-----------------------------------------------------
## aws_ecs_service. An Amazon ECS service allows you to run and maintain a specified number of instances of a task definition simultaneously in an Amazon ECS cluster.
##-----------------------------------------------------
resource "aws_ecs_service" "fargate" {
  count                              = local.fargate_enabled ? 1 : 0
  name                               = module.labels.id
  cluster                            = var.fargate_cluster_name
  deployment_maximum_percent         = var.deployment_maximum_percent
  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent
  desired_count                      = var.desired_count
  enable_ecs_managed_tags            = var.enable_ecs_managed_tags
  health_check_grace_period_seconds  = local.lb_enabled ? var.health_check_grace_period_seconds : null
  enable_execute_command             = var.enable_execute_command
  force_new_deployment               = var.force_new_deployment
  wait_for_steady_state              = var.wait_for_steady_state
  platform_version                   = var.platform_version
  propagate_tags                     = var.propagate_tags
  scheduling_strategy                = var.scheduling_strategy
  task_definition                    = var.fargate_task_definition
  tags                               = module.labels.tags
  deployment_controller {
    type = var.type
  }

  capacity_provider_strategy {
    capacity_provider = var.fargate_capacity_provider_simple
    weight            = var.weight_simple
  }

  capacity_provider_strategy {
    capacity_provider = var.fargate_capacity_provider_spot
    weight            = var.weight_spot
    base              = var.base
  }

  dynamic "load_balancer" {
    for_each = local.lb_enabled ? [1] : []
    content {
      target_group_arn = module.lb.main_target_group_arn
      container_name   = var.container_name
      container_port   = var.container_port
    }
  }

  dynamic "deployment_circuit_breaker" {
    for_each = var.deployment_circuit_breaker_enabled ? [1] : []
    content {
      enable   = true
      rollback = var.deployment_circuit_breaker_rollback
    }
  }

  network_configuration {
    subnets          = var.subnets
    security_groups  = local.service_security_groups
    assign_public_ip = var.assign_public_ip
  }
  depends_on = [
    module.lb
  ]
}
