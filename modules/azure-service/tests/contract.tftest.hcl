mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id       = "11111111-1111-1111-1111-111111111111"
      subscription_id = "22222222-2222-2222-2222-222222222222"
    }
  }
  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-sample-api-prod/providers/Microsoft.OperationalInsights/workspaces/law-sample-api-prod"
    }
  }
  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-sample-api-prod/providers/Microsoft.Network/virtualNetworks/vnet-sample-api-prod/subnets/snet-apps"
    }
  }
  mock_resource "azurerm_key_vault" {
    defaults = {
      id        = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-sample-api-prod/providers/Microsoft.KeyVault/vaults/kvsampleapiprod"
      vault_uri = "https://kvsampleapiprod.vault.azure.net/"
    }
  }
  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-sample-api-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-sample-api-prod"
      principal_id = "33333333-3333-3333-3333-333333333333"
    }
  }
  mock_resource "azurerm_container_app_environment" {
    defaults = {
      id = "/subscriptions/22222222-2222-2222-2222-222222222222/resourceGroups/rg-sample-api-prod/providers/Microsoft.App/managedEnvironments/cae-sample-api-prod"
    }
  }
}

variables {
  name_prefix     = "sample-api"
  environment     = "prod"
  container_image = "myregistry.azurecr.io/sample-api:v1.0.0"
  secret_names    = ["db-password"]
  tags            = { owner = "platform-team" }
}

run "defaults_to_switzerlandnorth_and_protects_prod_vault" {
  command = plan

  assert {
    condition     = output.region == "switzerlandnorth"
    error_message = "Expected default Azure region to be switzerlandnorth (Zurich)."
  }

  assert {
    condition     = azurerm_key_vault.main.rbac_authorization_enabled == true
    error_message = "Key Vault must use RBAC authorization."
  }

  assert {
    condition     = azurerm_key_vault.main.purge_protection_enabled == true
    error_message = "Key Vault purge protection must be enabled in prod."
  }

  assert {
    condition     = azurerm_container_app.app.ingress[0].external_enabled == false
    error_message = "Container App ingress defaults to internal only."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.main.retention_in_days == 90
    error_message = "Expected 90-day Log Analytics retention in prod."
  }

  assert {
    condition     = output.effective_tags["managed_by"] == "opentofu" && output.effective_tags["service"] == "sample-api"
    error_message = "Mandatory governance tags must be merged."
  }
}

run "disables_purge_protection_in_dev" {
  command = plan

  variables {
    environment = "dev"
  }

  assert {
    condition     = azurerm_key_vault.main.purge_protection_enabled == false
    error_message = "Expected purge protection disabled in dev."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [var.environment]
}
