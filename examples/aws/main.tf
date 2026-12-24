provider "aws" {
  region = "eu-central-2"
}

module "api" {
  source = "../../modules/aws-service"

  name_prefix     = "sample-api"
  environment     = "staging"
  container_image = "123456789012.dkr.ecr.eu-central-2.amazonaws.com/sample-api:v1.0.0"
  secret_names    = ["db-password", "api-key"]
  tags            = { owner = "platform-team" }
}

output "service_id" {
  value = module.api.service_id
}
