provider "aws" {
  region = "eu-west-1"
}

locals {
  environment = "test"
  label_order = ["name", "environment"]
}

module "vpc" {
  source  = "clouddrove/vpc/aws"
  version = "2.0.5"

  name        = "vpc"
  repository  = "https://github.com/clouddrove/terraform-aws-vpc"
  environment = local.environment
  label_order = local.label_order
  cidr_block  = "10.10.0.0/16"
}

module "subnets" {
  source  = "clouddrove/subnet/aws"
  version = "2.0.3"

  name                = "subnets"
  repository          = "https://github.com/clouddrove/terraform-aws-subnet"
  environment         = local.environment
  label_order         = local.label_order
  nat_gateway_enabled = true
  availability_zones  = ["eu-west-1a", "eu-west-1b"]
  vpc_id              = module.vpc.vpc_id
  cidr_block          = module.vpc.vpc_cidr_block
  type                = "public-private"
  igw_id              = module.vpc.igw_id
  ipv6_cidr_block     = module.vpc.ipv6_cidr_block
}

data "aws_network_acls" "private" {
  filter {
    name   = "association.subnet-id"
    values = module.subnets.private_subnet_id
  }
}

resource "aws_network_acl_rule" "private_egress_allow" {
  network_acl_id = tolist(data.aws_network_acls.private.ids)[0]
  rule_number    = 90
  protocol       = "-1"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_rule" "private_ingress_ephemeral" {
  network_acl_id = tolist(data.aws_network_acls.private.ids)[0]
  rule_number    = 90
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "private_ingress_http_vpc" {
  network_acl_id = tolist(data.aws_network_acls.private.ids)[0]
  rule_number    = 91
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = module.vpc.vpc_cidr_block
  from_port      = 80
  to_port        = 80
}

module "fargate_cluster" {
  source = "../../"

  name        = "fargate"
  repository  = "https://github.com/clouddrove/terraform-aws-ecs"
  environment = local.environment
  label_order = local.label_order
  enabled     = true

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.subnets.private_subnet_id
  lb_subnet  = module.subnets.public_subnet_id

  fargate_cluster_enabled = true
  ecs_settings_enabled    = "enabled"
  fargate_cluster_cp      = ["FARGATE", "FARGATE_SPOT"]

  ## Disable service + task definition — cluster only
  ec2_cluster_enabled = false
  ec2_service_enabled = false
  ec2_td_enabled      = false
  https_enabled       = false
  create_alb          = false
  lb_security_group   = ""
}

