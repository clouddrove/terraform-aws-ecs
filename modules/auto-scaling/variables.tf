#Module      : LABEL
#Description : Terraform label module variables.
variable "name" {
  type        = string
  default     = ""
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "repository" {
  type        = string
  default     = ""
  description = "Terraform current module repo"

  validation {
    # Empty is allowed (the default); otherwise it must be an https URL.
    condition     = var.repository == "" || can(regex("^https://", var.repository))
    error_message = "The module-repo value must be a valid Git repo link."
  }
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

## EC2

variable "enabled" {
  type        = bool
  default     = false
  description = "Whether to create the resources. Set to `false` to prevent the module from creating any resources."
}

variable "image_id" {
  type        = string
  default     = ""
  sensitive   = true
  description = "The EC2 image ID to launch."
}

variable "instance_type" {
  type        = string
  default     = "t2.medium"
  sensitive   = true
  description = "Instance type to launch."
}

variable "key_name" {
  type        = string
  default     = ""
  description = "The SSH key name that should be used for the instance."
}

variable "associate_public_ip_address" {
  type        = bool
  default     = false
  description = "Associate a public IP address with an instance in a VPC."
}

variable "ebs_optimized" {
  type        = bool
  default     = true
  description = "If true, the launched EC2 instance will be EBS-optimized."
}

variable "fargate_cluster_enabled" {
  type        = bool
  default     = false
  description = "Whether fargate cluster is enabled or not."
}

variable "cluster_name" {
  type        = string
  default     = ""
  description = "The name of the ECS cluster."
}

variable "enable_monitoring" {
  type        = bool
  default     = true
  description = "Enable/disable detailed monitoring."
}

variable "max_size" {
  type        = number
  default     = 3
  description = "The maximum size of the autoscale group."
}

variable "min_size" {
  type        = number
  default     = 0
  description = "The minimum size of the autoscale group."
}

variable "subnet_ids" {
  type        = list(string)
  default     = []
  sensitive   = true
  description = "A list of subnet IDs to launch resources in."
}

variable "default_cooldown" {
  type        = number
  default     = 150
  description = "The amount of time, in seconds, after a scaling activity completes before another scaling activity can start."
}

variable "health_check_grace_period" {
  type        = number
  default     = 300
  description = "Time (in seconds) after instance comes into service before checking health."
}

variable "health_check_type" {
  type        = string
  default     = "EC2"
  description = "Controls how health checking is done. Valid values are `EC2` or `ELB`."
}

variable "force_delete" {
  type        = bool
  default     = false
  description = "Allows deleting the autoscaling group without waiting for all instances in the pool to terminate. You can force an autoscaling group to delete even if it's in the process of scaling a resource. Normally, Terraform drains all the instances before deleting the group. This bypasses that behavior and potentially leaves resources dangling."
}

variable "load_balancers" {
  type        = list(string)
  default     = []
  sensitive   = true
  description = "A list of elastic load balancer names to add to the autoscaling group names. Only valid for classic load balancers. For ALBs, use `target_group_arns` instead."
}

variable "target_group_arns" {
  type        = list(string)
  default     = []
  sensitive   = true
  description = "A list of aws_alb_target_group ARNs, for use with Application Load Balancing."
}

variable "termination_policies" {
  type        = list(string)
  default     = ["Default"]
  description = "A list of policies to decide how the instances in the auto scale group should be terminated. The allowed values are `OldestInstance`, `NewestInstance`, `OldestLaunchConfiguration`, `ClosestToNextInstanceHour`, `Default`."
}

variable "suspended_processes" {
  type        = list(string)
  default     = []
  sensitive   = true
  description = "A list of processes to suspend for the AutoScaling Group. The allowed values are `Launch`, `Terminate`, `HealthCheck`, `ReplaceUnhealthy`, `AZRebalance`, `AlarmNotification`, `ScheduledActions`, `AddToLoadBalancer`. Note that if you suspend either the `Launch` or `Terminate` process types, it can prevent your autoscaling group from functioning properly."
}

variable "metrics_granularity" {
  type        = string
  default     = "1Minute"
  description = "The granularity to associate with the metrics to collect. The only valid value is 1Minute."
}

variable "enabled_metrics" {
  type        = list(string)
  default     = ["GroupMinSize", "GroupMaxSize", "GroupDesiredCapacity", "GroupInServiceInstances", "GroupPendingInstances", "GroupStandbyInstances", "GroupTerminatingInstances", "GroupTotalInstances"]
  description = "A list of metrics to collect. The allowed values are `GroupMinSize`, `GroupMaxSize`, `GroupDesiredCapacity`, `GroupInServiceInstances`, `GroupPendingInstances`, `GroupStandbyInstances`, `GroupTerminatingInstances`, `GroupTotalInstances`."
}

variable "wait_for_capacity_timeout" {
  type        = string
  default     = "15m"
  description = "A maximum duration that Terraform should wait for ASG instances to be healthy before timing out. Setting this to '0' causes Terraform to skip all Capacity Waiting behavior."
}

variable "min_elb_capacity" {
  type        = number
  default     = 0
  description = "Setting this causes Terraform to wait for this number of instances to show up healthy in the ELB only on creation. Updates will not wait on ELB instance number changes."
}

variable "protect_from_scale_in" {
  type        = bool
  default     = false
  description = "Allows setting instance protection. The autoscaling group will not select instances with this setting for terminination during scale in events."
}

variable "service_linked_role_arn" {
  type        = string
  default     = ""
  sensitive   = true
  description = "The ARN of the service-linked role that the ASG will use to call other AWS services."
}

variable "autoscaling_policies_enabled" {
  type        = bool
  default     = false
  description = "Whether to create `aws_autoscaling_policy` and `aws_cloudwatch_metric_alarm` resources to control Auto Scaling."
}

variable "scale_up_cooldown_seconds" {
  type        = number
  default     = 60
  description = "The amount of time, in seconds, after a scaling activity completes and before the next scaling activity can start."
}

variable "scale_up_scaling_adjustment" {
  type        = number
  default     = 1
  description = "The number of instances by which to scale. `scale_up_adjustment_type` determines the interpretation of this number (e.g. as an absolute number or as a percentage of the existing Auto Scaling group size). A positive increment adds to the current capacity and a negative value removes from the current capacity."
}

variable "scale_up_adjustment_type" {
  type        = string
  default     = "ChangeInCapacity"
  description = "Specifies whether the adjustment is an absolute number or a percentage of the current capacity. Valid values are `ChangeInCapacity`, `ExactCapacity` and `PercentChangeInCapacity`."
}

variable "scale_up_policy_type" {
  type        = string
  default     = "SimpleScaling"
  description = "The scalling policy type, either `SimpleScaling`, `StepScaling` or `TargetTrackingScaling`."
}

variable "scale_down_cooldown_seconds" {
  type        = number
  default     = 60
  description = "The amount of time, in seconds, after a scaling activity completes and before the next scaling activity can start."
}

variable "scale_down_scaling_adjustment" {
  type        = number
  default     = -1
  description = "The number of instances by which to scale. `scale_down_scaling_adjustment` determines the interpretation of this number (e.g. as an absolute number or as a percentage of the existing Auto Scaling group size). A positive increment adds to the current capacity and a negative value removes from the current capacity."
}

variable "scale_down_adjustment_type" {
  type        = string
  default     = "ChangeInCapacity"
  description = "Specifies whether the adjustment is an absolute number or a percentage of the current capacity. Valid values are `ChangeInCapacity`, `ExactCapacity` and `PercentChangeInCapacity`."
}

variable "scale_down_policy_type" {
  type        = string
  default     = "SimpleScaling"
  description = "The scalling policy type, either `SimpleScaling`, `StepScaling` or `TargetTrackingScaling`."
}

variable "memory_reservation_high_evaluation_periods" {
  type        = number
  default     = 1
  description = "The number of periods over which data is compared to the specified threshold."
}

variable "memory_reservation_high_period_seconds" {
  type        = number
  default     = 120
  description = "The period in seconds over which the specified statistic is applied."
}

variable "memory_reservation_high_threshold_percent" {
  type        = number
  default     = 80
  description = "The value against which the specified statistic is compared."
}

variable "memory_reservation_high_statistic" {
  type        = string
  default     = "Average"
  description = "The statistic to apply to the alarm's associated metric. Either of the following is supported: `SampleCount`, `Average`, `Sum`, `Minimum`, `Maximum`."
}

variable "memory_reservation_low_evaluation_periods" {
  type        = number
  default     = 1
  description = "The number of periods over which data is compared to the specified threshold."
}

variable "memory_reservation_low_period_seconds" {
  type        = number
  default     = 60
  description = "The period in seconds over which the specified statistic is applied."
}

variable "memory_reservation_low_threshold_percent" {
  type        = number
  default     = 20
  description = "The value against which the specified statistic is compared."
}

variable "memory_reservation_low_statistic" {
  type        = string
  default     = "Average"
  description = "The statistic to apply to the alarm's associated metric. Either of the following is supported: `SampleCount`, `Average`, `Sum`, `Minimum`, `Maximum`."
}

variable "volume_size" {
  type        = number
  default     = 50
  description = "The size of ebs volume."
}

variable "volume_type" {
  type        = string
  default     = "gp3"
  description = "The EBS volume type for the root volume (`gp3`, `gp2`, `io1`, `io2`, `standard`)."
}

variable "ebs_encryption" {
  type        = bool
  default     = false
  description = "Enables EBS encryption on the volume (Default: false). Cannot be used with snapshot_id."
}

variable "lb_security_group" {
  type        = string
  default     = ""
  sensitive   = true
  description = "The LB security groups."
}

variable "vpc_id" {
  type        = string
  default     = ""
  sensitive   = true
  description = "VPC ID for the EKS cluster."
}

variable "additional_security_group_ids" {
  type        = list(string)
  default     = []
  sensitive   = true
  description = "Additional list of security groups that will be attached to the autoscaling group."
}

variable "retention_in_days" {
  type        = number
  default     = 30
  description = "The retention of cloud watch logs."
}

variable "kms_key_arn" {
  type        = string
  default     = ""
  sensitive   = true
  description = "AWS Key Management Service (AWS KMS) customer master key (CMK) to use when creating the encrypted volume. encrypted must be set to true when this is set."
}

variable "cloudwatch_prefix" {
  type        = string
  default     = ""
  description = "The prefix of cloudwatch logs."
}

## Spot

variable "spot_enabled" {
  type        = bool
  default     = false
  description = "Whether to create the spot instance. Set to `false` to prevent the module from creating any  spot instances."
}

variable "spot_price" {
  type        = number
  default     = 1
  description = "The maximum hourly price you're willing to pay for the Spot Instances."
}

variable "spot_instance_type" {
  type        = string
  default     = "t2.medium"
  description = "Sport instance type to launch."
}

variable "spot_max_size" {
  type        = number
  default     = 3
  description = "The maximum size of the spot autoscale group."
}

variable "spot_min_size" {
  type        = number
  default     = 0
  description = "The minimum size of the spot autoscale group."
}

variable "scheduler_down" {
  type        = string
  default     = "0 19 * * MON-FRI"
  description = "What is the recurrency for scaling up operations ?"
}

variable "scheduler_up" {
  type        = string
  default     = "0 6 * * MON-FRI"
  description = "What is the recurrency for scaling down operations ?"
}

variable "min_size_scaledown" {
  type        = number
  default     = 0
  description = "The minimum size for the Auto Scaling group. Default 0. Set to -1 if you don't want to change the minimum size at the scheduled time."
}

variable "max_size_scaledown" {
  type        = number
  default     = 1
  description = "The maximum size for the Auto Scaling group. Default 0. Set to -1 if you don't want to change the minimum size at the scheduled time."
}

variable "spot_min_size_scaledown" {
  type        = number
  default     = 0
  description = "The minimum size for the Auto Scaling group of spot instances. Default 0. Set to -1 if you don't want to change the minimum size at the scheduled time."
}

variable "spot_max_size_scaledown" {
  type        = number
  default     = 1
  description = "The maximum size for the Auto Scaling group of spot instances. Default 0. Set to -1 if you don't want to change the minimum size at the scheduled time."
}

variable "scale_down_desired" {
  type        = number
  default     = 0
  description = " The number of Amazon EC2 instances that should be running in the group."
}

variable "spot_scale_down_desired" {
  type        = number
  default     = 0
  description = " The number of Amazon EC2 instances that should be running in the group."
}

variable "scale_up_desired" {
  type        = number
  default     = 0
  description = " The number of Amazon EC2 instances that should be running in the group."
}

variable "spot_scale_up_desired" {
  type        = number
  default     = 0
  description = " The number of Amazon EC2 instances that should be running in the group."
}

variable "schedule_enabled" {
  type        = bool
  default     = false
  description = "AutoScaling Schedule resource"
}

variable "spot_schedule_enabled" {
  type        = bool
  default     = false
  description = "AutoScaling Schedule resource for spot"
}

variable "user_data" {
  type        = string
  default     = null
  description = "Custom user data script (plain text, not base64). Overrides the bundled `user-data.tpl`, which targets the legacy Amazon Linux ECS AMI. Use this for Amazon Linux 2023 ECS-optimized AMIs."
}

variable "metadata_http_tokens" {
  type        = string
  default     = "optional"
  description = "IMDS token requirement for instances. Set to `required` to enforce IMDSv2 (recommended)."

  validation {
    condition     = contains(["optional", "required"], var.metadata_http_tokens)
    error_message = "metadata_http_tokens must be either \"optional\" or \"required\"."
  }
}

variable "metadata_http_put_response_hop_limit" {
  type        = number
  default     = 2
  description = "IMDS PUT response hop limit. Must be at least 2 for containers in bridge mode to reach IMDSv2."
}

variable "root_device_name" {
  type        = string
  default     = "/dev/xvda"
  description = "Root device name of the AMI. `/dev/xvda` for the Amazon Linux ECS-optimized AMIs."
}

variable "ebs_kms_key_id" {
  type        = string
  default     = null
  description = "KMS key ARN to encrypt the root EBS volume with when `ebs_encryption` is true. Defaults to the AWS-managed EBS key. The key policy must allow the Auto Scaling service-linked role."
}
