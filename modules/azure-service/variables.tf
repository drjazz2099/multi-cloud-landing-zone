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
  description = "Azure region (defaults to switzerlandnorth Zurich)."
  type        = string
  default     = "switzerlandnorth"
}

variable "vnet_cidr" {
  description = "CIDR block for the virtual network."
  type        = string
  default     = "10.30.0.0/16"
}

variable "container_image" {
  description = "Container image URI to run on Azure Container Apps."
  type        = string
}

variable "container_port" {
  description = "Container port exposed by the application."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "vCPU allocation for the Container App."
  type        = number
  default     = 0.5
}

variable "memory_mb" {
  description = "Memory allocation in MiB (converted to Gi for Azure Container Apps)."
  type        = number
  default     = 1024
}

variable "min_instances" {
  description = "Minimum replica count."
  type        = number
  default     = 1
  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances must be non-negative."
  }
}

variable "max_instances" {
  description = "Maximum replica count."
  type        = number
  default     = 4
  validation {
    condition     = var.max_instances >= var.min_instances
    error_message = "max_instances must be greater than or equal to min_instances."
  }
}

variable "secret_names" {
  description = "Key Vault secret names provisioned as empty references (values populated out-of-band)."
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "Log Analytics retention in days (null uses 90 in prod, 30 otherwise)."
  type        = number
  default     = null
}

variable "tags" {
  description = "Additional tags merged with mandatory governance tags."
  type        = map(string)
  default     = {}
}
