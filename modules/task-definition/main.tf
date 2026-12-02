locals {
  ec2_enabled     = var.enabled && var.ec2_td_enabled ? true : false
  fargate_enabled = var.enabled && var.fargate_td_enabled ? true : false

  # Inline JSON takes precedence over the file path.
  container_definitions = var.container_definitions != null ? var.container_definitions : (
    var.file_name != "" ? file(var.file_name) : null
  )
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
  label_order = var.label_order
  extra_tags  = var.extra_tags
}

##-----------------------------------------------------
## When your trusted identities assume IAM roles, they are granted only the permissions scoped by those IAM roles.
##-----------------------------------------------------
module "iam-role-td" {
  source             = "clouddrove/iam-role/aws"
  version            = "1.4.0"
  name               = format("%s-td", var.name)
  environment        = var.environment
  label_order        = var.label_order
  enabled            = local.ec2_enabled || local.fargate_enabled
  assume_role_policy = data.aws_iam_policy_document.assume_role_td.json
  policy_enabled     = true
  policy_arn         = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

data "aws_iam_policy_document" "assume_role_td" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

##-----------------------------------------------------
## aws_ecs_task_definition. Manages a revision of an ECS task definition to be used in aws_ecs_service .
##-----------------------------------------------------
resource "aws_ecs_task_definition" "ec2" {
  count                    = local.ec2_enabled ? 1 : 0
  family                   = module.labels.id
  container_definitions    = local.container_definitions
  task_role_arn            = var.task_role_arn != "" ? var.task_role_arn : null
  execution_role_arn       = module.iam-role-td.arn
  network_mode             = var.network_mode
  ipc_mode                 = var.ipc_mode
  pid_mode                 = var.pid_mode
  cpu                      = var.cpu
  memory                   = var.memory
  requires_compatibilities = ["EC2"]
  tags                     = module.labels.tags

  lifecycle {
    precondition {
      condition     = local.container_definitions != null
      error_message = "Either `container_definitions` or `file_name` must be set when a task definition is enabled."
    }
  }
}

##-----------------------------------------------------
## Each separate source of logs in CloudWatch Logs makes up a separate log stream. A log group is a group of log streams that share the same retention, monitoring, and access control settings.
##-----------------------------------------------------
resource "aws_cloudwatch_log_group" "ec2-container" {
  count             = local.ec2_enabled ? 1 : 0
  name              = var.container_log_group_name
  retention_in_days = var.retention_in_days
  kms_key_id        = var.kms_key_arn != "" ? var.kms_key_arn : null
  tags              = module.labels.tags
}

##-----------------------------------------------------
## aws_ecs_task_definition. Manages a revision of an ECS task definition to be used in aws_ecs_service .
##-----------------------------------------------------
resource "aws_ecs_task_definition" "fargate" {
  count                    = local.fargate_enabled ? 1 : 0
  family                   = module.labels.id
  container_definitions    = local.container_definitions
  task_role_arn            = var.task_role_arn != "" ? var.task_role_arn : null
  execution_role_arn       = module.iam-role-td.arn
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  requires_compatibilities = ["FARGATE"]
  tags                     = module.labels.tags

  dynamic "runtime_platform" {
    for_each = var.runtime_platform != null ? [var.runtime_platform] : []
    content {
      cpu_architecture        = runtime_platform.value.cpu_architecture
      operating_system_family = runtime_platform.value.operating_system_family
    }
  }

  dynamic "ephemeral_storage" {
    for_each = var.ephemeral_storage_size_in_gib != null ? [var.ephemeral_storage_size_in_gib] : []
    content {
      size_in_gib = ephemeral_storage.value
    }
  }

  lifecycle {
    precondition {
      condition     = local.container_definitions != null
      error_message = "Either `container_definitions` or `file_name` must be set when a task definition is enabled."
    }
  }
}

##-----------------------------------------------------
## Each separate source of logs in CloudWatch Logs makes up a separate log stream. A log group is a group of log streams that share the same retention, monitoring, and access control settings.
##-----------------------------------------------------
resource "aws_cloudwatch_log_group" "fargate-container" {
  count             = local.fargate_enabled ? 1 : 0
  name              = var.container_log_group_name
  retention_in_days = var.retention_in_days
  kms_key_id        = var.kms_key_arn != "" ? var.kms_key_arn : null
  tags              = module.labels.tags
}
