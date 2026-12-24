variable "name_prefix" {
  description = "DNS-safe lowercase prefix for resource names."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,28}[a-z0-9]$", var.name_prefix))
    error_message = "name_prefix must be 3-30 lowercase alphanumeric characters or hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "region" {
  description = "AWS region (defaults to eu-central-2 Zurich)."
  type        = string
  default     = "eu-central-2"
}

variable "vpc_cidr" {
  description = "CIDR block for the service VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "container_image" {
  description = "Container image URI to run on ECS Fargate."
  type        = string
}

variable "container_port" {
  description = "Container port exposed by the application."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Fargate CPU units (256, 512, 1024, etc.)."
  type        = number
  default     = 256
}

variable "memory_mb" {
  description = "Fargate memory in MiB."
  type        = number
  default     = 512
}

variable "min_instances" {
  description = "Minimum ECS task count."
  type        = number
  default     = 1
  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances must be non-negative."
  }
}

variable "max_instances" {
  description = "Maximum ECS task count for autoscaling."
  type        = number
  default     = 4
  validation {
    condition     = var.max_instances >= var.min_instances
    error_message = "max_instances must be greater than or equal to min_instances."
  }
}

variable "secret_names" {
  description = "Secrets Manager secret names provisioned as empty shells (values populated out-of-band)."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days (null uses 90 in prod, 14 otherwise)."
  type        = number
  default     = null
}

variable "tags" {
  description = "Additional tags merged with mandatory governance tags."
  type        = map(string)
  default     = {}
}
