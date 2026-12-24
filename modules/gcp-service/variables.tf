variable "project_id" {
  description = "Target GCP project ID."
  type        = string
}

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
  description = "GCP region (defaults to europe-west6 Zurich)."
  type        = string
  default     = "europe-west6"
}

variable "subnet_cidr" {
  description = "CIDR block for the private subnet."
  type        = string
  default     = "10.40.0.0/20"
}

variable "container_image" {
  description = "Container image URI to run on Cloud Run v2."
  type        = string
}

variable "container_port" {
  description = "Container port exposed by the application."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Cloud Run CPU allocation (string per GCP provider spec, e.g. \"1\", \"2\")."
  type        = string
  default     = "1"
}

variable "memory_mb" {
  description = "Memory allocation in MiB."
  type        = number
  default     = 512
}

variable "min_instances" {
  description = "Minimum Cloud Run instance count."
  type        = number
  default     = 1
  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances must be non-negative."
  }
}

variable "max_instances" {
  description = "Maximum Cloud Run instance count."
  type        = number
  default     = 4
  validation {
    condition     = var.max_instances >= var.min_instances
    error_message = "max_instances must be greater than or equal to min_instances."
  }
}

variable "secret_names" {
  description = "Secret Manager secret names replicated in var.region (values populated out-of-band)."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional labels merged with mandatory governance labels."
  type        = map(string)
  default     = {}
}
