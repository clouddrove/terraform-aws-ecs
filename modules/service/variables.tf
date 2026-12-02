#Module      : LABEL
#Description : Terraform label module variables.
variable "name" {
  type        = string
  default     = ""
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "environment" {
  type        = string
  default     = ""
  description = "Environment (e.g. `prod`, `dev`, `staging`)."
}

variable "label_order" {
  type        = list(any)
  default     = []
  description = "Label order, e.g. `name`,`application`."
}

variable "attributes" {
  type        = list(any)
  default     = []
  description = "Additional attributes (e.g. `1`)."
}

variable "repository" {
  type        = string
  default     = ""
  description = "Terraform current module repo"
}

variable "managedby" {
  type        = string
  default     = "hello@clouddrove.com"
  description = "ManagedBy, eg 'CloudDrove'."
}
variable "extra_tags" {
  type        = map(string)
  default     = {}
  description = "Additional tags (e.g. map(`CostCenter`,`platform`))."
}


variable "delimiter" {
  type        = string
  default     = "-"
  description = "Delimiter to be used between `organization`, `environment`, `name` and `attributes`."
}

## Service
variable "enabled" {
  type        = bool
  default     = false
  description = "Whether to create the resources. Set to `false` to prevent the module from creating any resources."
}

variable "ec2_service_enabled" {
  type        = bool
  default     = false
  description = "Whether EC2 launch type is enabled."
}

variable "fargate_service_enabled" {
  type        = bool
  default     = false
  description = "Whether fargate launch type is enabled or not."
}

variable "ec2_cluster_name" {
  type        = string
  default     = ""
  description = "The name of the ECS cluster."
}

variable "fargate_cluster_name" {
  type        = string
  default     = ""
  description = "The name of the ECS cluster."
}

variable "deployment_maximum_percent" {
  type        = number
  default     = 200
  description = "The upper limit (as a percentage of the service's desiredCount) of the number of running tasks that can be running in a service during a deployment."
}

variable "deployment_minimum_healthy_percent" {
  type        = number
  default     = 100
  description = "The lower limit (as a percentage of the service's desiredCount) of the number of running tasks that must remain running and healthy in a service during a deployment."
}

variable "desired_count" {
  type        = number
  default     = 0
  description = "The number of instances of the task definition to place and keep running."
}

variable "enable_ecs_managed_tags" {
  type        = bool
  default     = false
  description = "Specifies whether to enable Amazon ECS managed tags for the tasks within the service."
}

variable "health_check_grace_period_seconds" {
  type        = number
  default     = 60
  description = "Seconds to ignore failing load balancer health checks on newly instantiated tasks to prevent premature shutdown, up to 2147483647."
}

variable "propagate_tags" {
  type        = string
  default     = "SERVICE"
  description = " Specifies whether to propagate the tags from the task definition or the service to the tasks. The valid values are SERVICE and TASK_DEFINITION."
}

variable "scheduling_strategy" {
  type        = string
  default     = "REPLICA"
  description = "The scheduling strategy to use for the service. The valid values are REPLICA and DAEMON."
}

variable "ec2_task_definition" {
  type        = string
  default     = ""
  description = "The family and revision (family:revision) or full ARN of the task definition that you want to run in your service."
}

variable "fargate_task_definition" {
  type        = string
  default     = ""
  description = "The family and revision (family:revision) or full ARN of the task definition that you want to run in your service."
}

variable "fargate_capacity_provider_simple" {
  type        = string
  default     = ""
  description = "The name of the capacity provider."
}

variable "fargate_capacity_provider_spot" {
  type        = string
  default     = ""
  description = "The name of the capacity provider."
}

variable "base" {
  type        = number
  default     = 1
  description = "The number of tasks, at a minimum, to run on the specified capacity provider."
}

variable "weight_simple" {
  type        = number
  default     = 1
  description = "The relative percentage of the total number of launched tasks that should use the specified capacity provider."
}

variable "weight_spot" {
  type        = number
  default     = 1
  description = "The relative percentage of the total number of launched tasks that should use the specified capacity provider."
}

variable "type" {
  type        = string
  default     = "ECS"
  description = "Type of deployment controller. Valid values: CODE_DEPLOY, ECS. Default: ECS."
}

variable "container_name" {
  type        = string
  default     = ""
  description = "The name of the container to associate with the load balancer (as it appears in a container definition)."
}

variable "container_port" {
  type        = number
  default     = 0
  description = "The port on the container to associate with the load balancer."
}

variable "subnets" {
  type        = list(string)
  default     = []
  description = "The subnets associated with the task or service."
}

variable "lb_subnet" {
  type        = list(string)
  default     = []
  description = "The subnet associated with the load balancer."
}

variable "vpc_id" {
  type        = string
  default     = ""
  description = "VPC ID for the EKS cluster."
}

variable "assign_public_ip" {
  type        = bool
  default     = false
  description = "Assign a public IP address to the ENI (Fargate launch type only). Valid values are true or false. Default false."
}

variable "platform_version" {
  type        = string
  default     = "LATEST"
  description = "The platform version on which to run your service."
}

variable "ec2_awsvpc_enabled" {
  type        = bool
  default     = false
  description = "AWSVPC network mode is enabled or not."
}

variable "target_type" {
  type        = string
  default     = ""
  description = "The target type for load balancer."
}

variable "network_mode" {
  type        = string
  default     = ""
  description = "The Docker networking mode to use for the containers in the task. The valid values are none, bridge, awsvpc, and host."
}

variable "listener_certificate_arn" {
  type        = string
  sensitive   = true
  default     = ""
  description = "The ARN of the SSL server certificate. Exactly one certificate is required if the protocol is HTTPS."
}

##-----------------------------------------------------
## Load balancer
##-----------------------------------------------------
variable "lb_enabled" {
  type        = bool
  default     = true
  description = "Whether to create the Application Load Balancer and attach it to the service."
}

variable "lb_name" {
  type        = string
  default     = "alb"
  description = "Name of the ALB (the `test` environment suffix is added by the ALB module). Change this when running more than one deployment in the same account/region, otherwise the ALB names collide. Changing it replaces the ALB."
}

variable "lb_internal" {
  type        = bool
  default     = true
  description = "Whether the ALB is internal (true) or internet-facing (false)."
}

variable "lb_enable_deletion_protection" {
  type        = bool
  default     = false
  description = "Enable deletion protection on the ALB. Recommended for production."
}

variable "lb_https_enabled" {
  type        = bool
  default     = true
  description = "Whether to create the HTTPS listener. Requires `listener_certificate_arn`."
}

variable "lb_http_enabled" {
  type        = bool
  default     = true
  description = "Whether to create the HTTP listener."
}

variable "lb_security_group_ids" {
  type        = list(string)
  default     = []
  description = "Existing security groups to attach to the ALB. When empty, the ALB module creates its own security group."
}

variable "lb_allowed_cidrs" {
  type        = list(string)
  default     = []
  description = "CIDR blocks allowed to reach the ALB on `lb_allowed_ports` (only used with the ALB-managed security group). Without this the ALB security group has no ingress rules."
}

variable "lb_allowed_ports" {
  type        = list(number)
  default     = [80, 443]
  description = "Ports opened on the ALB-managed security group for `lb_allowed_cidrs`."
}

variable "lb_ssl_policy" {
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  description = "SSL policy for the HTTPS listener."
}

variable "health_check_path" {
  type        = string
  default     = "/"
  description = "Target group health check path."
}

variable "health_check_matcher" {
  type        = string
  default     = "200-399"
  description = "HTTP codes to treat as a healthy target."
}

##-----------------------------------------------------
## Service features
##-----------------------------------------------------
variable "service_security_group_ids" {
  type        = list(string)
  default     = []
  description = "Security groups for the service ENIs (awsvpc / Fargate only). When empty, AWS attaches the VPC default security group."
}

variable "enable_execute_command" {
  type        = bool
  default     = false
  description = "Enable ECS Exec (`aws ecs execute-command`) for the service tasks. The task role needs the SSM messages permissions."
}

variable "deployment_circuit_breaker_enabled" {
  type        = bool
  default     = false
  description = "Enable the ECS deployment circuit breaker (only for the `ECS` deployment controller)."
}

variable "deployment_circuit_breaker_rollback" {
  type        = bool
  default     = true
  description = "Roll back to the last successful deployment when the circuit breaker trips."
}

variable "force_new_deployment" {
  type        = bool
  default     = false
  description = "Force a new deployment of the service on every apply (e.g. to pick up a new image with the same tag)."
}

variable "wait_for_steady_state" {
  type        = bool
  default     = false
  description = "Make Terraform wait until the service reaches a steady state before continuing."
}
