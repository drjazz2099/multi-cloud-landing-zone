terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
  }
}

variable "region" {
  type    = string
  default = "switzerlandnorth"
}

variable "name_prefix" {
  type    = string
  default = "tfstate"
}

variable "github_repo" {
  description = "GitHub repository allowed to assume the identity (e.g. my-org/my-infra)."
  type        = string
}

variable "allowed_ref" {
  type    = string
  default = "refs/heads/main"
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "state" {
  name     = "rg-${var.name_prefix}"
  location = var.region
  tags     = { managed_by = "opentofu", purpose = "tfstate" }
}

resource "azurerm_storage_account" "state" {
  name                            = replace("st${var.name_prefix}ch", "-", "")
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
  }
}

resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

resource "azurerm_user_assigned_identity" "github_deploy" {
  name                = "id-github-actions-deploy"
  resource_group_name = azurerm_resource_group.state.name
  location            = azurerm_resource_group.state.location
}

resource "azurerm_federated_identity_credential" "github_deploy" {
  name                      = "github-main"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_deploy.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_repo}:ref:${var.allowed_ref}"
}

resource "azurerm_role_assignment" "state_access" {
  scope                = azurerm_storage_container.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.github_deploy.principal_id
}

output "storage_account_name" {
  value = azurerm_storage_account.state.name
}

output "deploy_client_id" {
  value = azurerm_user_assigned_identity.github_deploy.client_id
}
