provider "google" {
  project = "example-project-123"
  region  = "europe-west6"
}

module "api" {
  source = "../../modules/gcp-service"

  project_id      = "example-project-123"
  name_prefix     = "sample-api"
  environment     = "staging"
  container_image = "europe-west6-docker.pkg.dev/example-project-123/apps/sample-api:v1.0.0"
  secret_names    = ["db-password", "api-key"]
  tags            = { owner = "platform-team" }
}

output "service_id" {
  value = module.api.service_id
}
