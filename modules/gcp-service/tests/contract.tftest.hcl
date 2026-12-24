mock_provider "google" {}

variables {
  project_id      = "example-project-123"
  name_prefix     = "sample-api"
  environment     = "prod"
  container_image = "europe-west6-docker.pkg.dev/example-project-123/apps/sample-api:v1.0.0"
  secret_names    = ["db-password"]
  tags            = { owner = "platform-team" }
}

run "defaults_to_zurich_and_pins_secret_residency" {
  command = plan

  assert {
    condition     = output.region == "europe-west6"
    error_message = "Expected default GCP region to be europe-west6 (Zurich)."
  }

  assert {
    condition     = google_compute_subnetwork.private.private_ip_google_access == true
    error_message = "Private Google Access must be enabled."
  }

  assert {
    condition     = google_cloud_run_v2_service.app.ingress == "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    error_message = "Cloud Run ingress must default to internal load balancer."
  }

  assert {
    condition     = google_secret_manager_secret.app["db-password"].replication[0].user_managed[0].replicas[0].location == "europe-west6"
    error_message = "Secret replication must stay pinned to europe-west6."
  }

  assert {
    condition     = output.effective_tags["managed_by"] == "opentofu" && output.effective_tags["environment"] == "prod"
    error_message = "Mandatory governance labels must be merged."
  }
}

run "rejects_invalid_name_prefix" {
  command = plan

  variables {
    name_prefix = "BAD_NAME"
  }

  expect_failures = [var.name_prefix]
}
