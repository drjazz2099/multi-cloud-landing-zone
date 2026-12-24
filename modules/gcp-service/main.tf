locals {
  name = "${var.name_prefix}-${var.environment}"
  effective_tags = merge(var.tags, {
    managed_by  = "opentofu"
    environment = var.environment
    service     = var.name_prefix
  })
}

resource "google_compute_network" "main" {
  name                    = "${local.name}-vpc"
  project                 = var.project_id
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "private" {
  name                     = "${local.name}-subnet"
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.main.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

resource "google_service_account" "app" {
  account_id   = substr("${var.name_prefix}-${var.environment}", 0, 28)
  display_name = "Workload identity for ${local.name}"
  project      = var.project_id
}

resource "google_secret_manager_secret" "app" {
  for_each  = toset(var.secret_names)
  project   = var.project_id
  secret_id = "${local.name}-${each.value}"
  labels    = local.effective_tags

  # Pin secret replication to var.region (europe-west6 Zurich) for data residency.
  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }
}

resource "google_secret_manager_secret_iam_member" "accessor" {
  for_each  = google_secret_manager_secret.app
  project   = var.project_id
  secret_id = each.value.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app.email}"
}

resource "google_cloud_run_v2_service" "app" {
  name     = local.name
  project  = var.project_id
  location = var.region
  ingress  = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
  labels   = local.effective_tags

  template {
    service_account = google_service_account.app.email

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    vpc_access {
      network_interfaces {
        network    = google_compute_network.main.name
        subnetwork = google_compute_subnetwork.private.name
      }
      egress = "PRIVATE_RANGES_ONLY"
    }

    containers {
      image = var.container_image

      ports {
        container_port = var.container_port
      }

      resources {
        limits = {
          cpu    = var.cpu
          memory = "${var.memory_mb}Mi"
        }
      }

      dynamic "env" {
        for_each = toset(var.secret_names)
        content {
          name = upper(replace(env.value, "-", "_"))
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.app[env.value].secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }
}
