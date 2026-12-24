provider "azurerm" {
  features {}
}

module "api" {
  source = "../../modules/azure-service"

  name_prefix     = "sample-api"
  environment     = "staging"
  container_image = "myregistry.azurecr.io/sample-api:v1.0.0"
  secret_names    = ["db-password", "api-key"]
  tags            = { owner = "platform-team" }
}

output "service_id" {
  value = module.api.service_id
}
