output "region" {
  value = var.region
}

output "network_id" {
  value = azurerm_virtual_network.main.id
}

output "identity_id" {
  value = azurerm_user_assigned_identity.app.id
}

output "secret_ids" {
  value = { for name in var.secret_names : name => "${azurerm_key_vault.main.vault_uri}secrets/${name}" }
}

output "service_id" {
  value = azurerm_container_app.app.id
}

output "effective_tags" {
  value = local.effective_tags
}
