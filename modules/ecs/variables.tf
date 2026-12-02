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

## ECS Cluster

variable "enabled" {
  type        = bool
  default     = false
  description = "Whether to create the resources. Set to `false` to prevent the module from creating any resources."
}

variable "ec2_cluster_enabled" {
  type        = bool
  default     = false
  description = "Whether ec2 cluster is enabled or not."
}

variable "fargate_cluster_enabled" {
  type        = bool
  default     = false
  description = "Whether fargate cluster is enabled or not."
}

variable "fargate_cluster_cp" {
  type        = list(string)
  default     = []
  description = "The names of the capacity providers to associate with the Fargate cluster (e.g. `FARGATE`, `FARGATE_SPOT`)."
}

variable "ecs_settings_enabled" {
  type        = string
  default     = ""
  description = "Value of the `containerInsights` cluster setting. One of `enabled`, `enhanced` or `disabled`. Leave empty to not manage the setting."

  validation {
    condition     = contains(["", "enabled", "enhanced", "disabled"], var.ecs_settings_enabled)
    error_message = "ecs_settings_enabled must be one of \"\", \"enabled\", \"enhanced\" or \"disabled\"."
  }
}
