output "region" {
  value = var.region
}

output "network_id" {
  value = google_compute_network.main.id
}

output "identity_id" {
  value = google_service_account.app.email
}

output "secret_ids" {
  value = { for k, s in google_secret_manager_secret.app : k => s.id }
}

output "service_id" {
  value = google_cloud_run_v2_service.app.id
}

output "effective_tags" {
  value = local.effective_tags
}
