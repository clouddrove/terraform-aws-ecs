locals {
  ec2_enabled     = var.enabled && var.ec2_cluster_enabled ? true : false
  fargate_enabled = var.enabled && var.fargate_cluster_enabled ? true : false
}

##-----------------------------------------------------------------------------
## Labels module called that will be used for naming and tags.
##-----------------------------------------------------------------------------
module "labels" {
  source      = "clouddrove/labels/aws"
  version     = "1.3.1"
  name        = var.name
  repository  = var.repository
  environment = var.environment
  managedby   = var.managedby
  delimiter   = var.delimiter
  attributes  = compact(concat(var.attributes, ["cluster"]))
  label_order = var.label_order
  extra_tags  = var.extra_tags
}

##-----------------------------------------------------------------------------
## An Amazon ECS cluster groups together tasks, and services, and allows for shared capacity and common configurations.
##-----------------------------------------------------------------------------
resource "aws_ecs_cluster" "ec2" {
  count = local.ec2_enabled ? 1 : 0
  name  = module.labels.id
  tags  = module.labels.tags

  dynamic "setting" {
    for_each = var.ecs_settings_enabled != "" ? [var.ecs_settings_enabled] : []
    content {
      name  = "containerInsights"
      value = setting.value
    }
  }
}

##-----------------------------------------------------------------------------
## An Amazon ECS cluster groups together tasks, and services, and allows for shared capacity and common configurations.
##-----------------------------------------------------------------------------
resource "aws_ecs_cluster" "fargate" {
  count = local.fargate_enabled ? 1 : 0
  name  = module.labels.id
  tags  = module.labels.tags

  # Previously `ecs_settings_enabled` was silently ignored for Fargate clusters.
  dynamic "setting" {
    for_each = var.ecs_settings_enabled != "" ? [var.ecs_settings_enabled] : []
    content {
      name  = "containerInsights"
      value = setting.value
    }
  }
}

##-----------------------------------------------------------------------------
## Manages the capacity providers of an ECS Cluster.
##-----------------------------------------------------------------------------
resource "aws_ecs_cluster_capacity_providers" "fargate" {
  count              = local.fargate_enabled ? 1 : 0
  cluster_name       = join("", aws_ecs_cluster.fargate[*].name)
  capacity_providers = var.fargate_cluster_cp
}

moved {
  from = aws_ecs_cluster_capacity_providers.example
  to   = aws_ecs_cluster_capacity_providers.fargate
}
