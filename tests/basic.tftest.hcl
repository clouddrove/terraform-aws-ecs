# Unit tests that run fully offline with a mocked AWS provider:
#   terraform init && terraform test

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:eu-west-1:123456789012:loadbalancer/app/test/50dc6c495c0c9188"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:eu-west-1:123456789012:targetgroup/test/73e2d6bc24d8a067"
    }
  }

  mock_resource "aws_lb_listener" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:eu-west-1:123456789012:listener/app/test/50dc6c495c0c9188/f2f7dc8efc522ab2"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/test"
    }
  }

  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::123456789012:policy/test"
    }
  }

  mock_resource "aws_iam_instance_profile" {
    defaults = {
      arn = "arn:aws:iam::123456789012:instance-profile/test"
    }
  }

  mock_resource "aws_ecs_cluster" {
    defaults = {
      arn = "arn:aws:ecs:eu-west-1:123456789012:cluster/test"
    }
  }

  mock_resource "aws_ecs_task_definition" {
    defaults = {
      arn = "arn:aws:ecs:eu-west-1:123456789012:task-definition/test:1"
    }
  }

  mock_resource "aws_autoscaling_policy" {
    defaults = {
      arn = "arn:aws:autoscaling:eu-west-1:123456789012:scalingPolicy:00000000-0000-0000-0000-000000000000:autoScalingGroupName/test:policyName/test"
    }
  }

  mock_resource "aws_launch_template" {
    defaults = {
      arn = "arn:aws:ec2:eu-west-1:123456789012:launch-template/lt-0123456789abcdef0"
      id  = "lt-0123456789abcdef0"
    }
  }
}

variables {
  name        = "app"
  environment = "test"
  label_order = ["name", "environment"]
  repository  = "https://github.com/clouddrove/terraform-aws-ecs"
  vpc_id      = "vpc-12345678"
  subnet_ids  = ["subnet-11111111", "subnet-22222222"]
  lb_subnet   = ["subnet-33333333", "subnet-44444444"]

  container_definitions = "[{\"name\":\"nginx\",\"image\":\"nginx:latest\",\"essential\":true,\"portMappings\":[{\"containerPort\":80}]}]"
  container_name        = "nginx"
}

run "disabled_creates_nothing" {
  command = apply

  variables {
    enabled = false
  }

  assert {
    condition     = output.lb_arn == ""
    error_message = "The ALB must not be created when the module is disabled."
  }

  assert {
    condition     = output.launch_template_id == "" && output.container_instance_security_group_id == ""
    error_message = "No EC2 resources must be created when the module is disabled."
  }

  assert {
    condition     = output.fargate_cluster_id == "" && output.ec2_cluster_id == ""
    error_message = "No cluster must be created when the module is disabled."
  }
}

run "fargate_service" {
  command = apply

  variables {
    enabled                            = true
    fargate_cluster_enabled            = true
    fargate_cluster_cp                 = ["FARGATE", "FARGATE_SPOT"]
    ecs_settings_enabled               = "enhanced"
    fargate_service_enabled            = true
    fargate_td_enabled                 = true
    fargate_capacity_provider_simple   = "FARGATE"
    fargate_capacity_provider_spot     = "FARGATE_SPOT"
    target_type                        = "ip"
    lb_name                            = "app-fargate"
    runtime_platform                   = { cpu_architecture = "ARM64" }
    service_security_group_ids         = ["sg-12345678"]
    enable_execute_command             = true
    deployment_circuit_breaker_enabled = true
  }

  assert {
    condition     = output.fargate_service_id != "" && output.fargate_td_arn != ""
    error_message = "The Fargate service and task definition must be created."
  }

  assert {
    condition     = output.lb_arn != "" && output.target_group_arn != ""
    error_message = "The ALB and target group must be created for the service."
  }

  assert {
    condition     = output.container_instance_security_group_id == "" && output.launch_template_id == ""
    error_message = "EC2 container instance resources must not be created for a Fargate cluster."
  }

  assert {
    condition     = output.task_execution_role_arn != ""
    error_message = "The task execution role must be created when a task definition is enabled."
  }
}

run "ec2_bridge_uses_launch_template" {
  command = apply

  variables {
    enabled                      = true
    ec2_cluster_enabled          = true
    ec2_service_enabled          = true
    ec2_td_enabled               = true
    autoscaling_policies_enabled = true
    spot_enabled                 = true
    image_id                     = "ami-12345678"
    network_mode                 = "bridge"
    target_type                  = "instance"
    lb_security_group            = "sg-87654321"
    metadata_http_tokens         = "required"
  }

  assert {
    condition     = output.launch_template_id != "" && output.spot_launch_template_id != ""
    error_message = "Launch templates must be created for the on-demand and spot ASGs."
  }

  assert {
    condition     = output.launch_configuration_id == output.launch_template_id
    error_message = "The deprecated launch_configuration_id output must alias the launch template ID."
  }

  assert {
    condition     = output.ec2_service_iam_role != ""
    error_message = "EC2 services in bridge mode behind an ALB need the ECS service role."
  }
}

run "no_load_balancer" {
  command = apply

  variables {
    enabled                          = true
    fargate_cluster_enabled          = true
    fargate_service_enabled          = true
    fargate_td_enabled               = true
    fargate_capacity_provider_simple = "FARGATE"
    fargate_capacity_provider_spot   = "FARGATE_SPOT"
    lb_enabled                       = false
  }

  assert {
    condition     = output.lb_arn == "" && output.lb_security_group_id == null
    error_message = "lb_enabled = false must not create the ALB or its security group."
  }

  assert {
    condition     = output.fargate_service_id != ""
    error_message = "The service must still be created without a load balancer."
  }
}

run "rejects_invalid_container_insights" {
  command = plan

  variables {
    ecs_settings_enabled = "on"
  }

  expect_failures = [var.ecs_settings_enabled]
}

run "rejects_invalid_network_mode" {
  command = plan

  variables {
    network_mode = "nat"
  }

  expect_failures = [var.network_mode]
}
