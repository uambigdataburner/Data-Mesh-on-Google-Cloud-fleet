terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = "pr-bigdata-2026-data-mesh"
  region  = "europe-central2"
}

resource "google_composer_environment" "fleet_domain" {
  name   = "fleetdomainairflow"
  region = "europe-central2"

  config {
    environment_size = "ENVIRONMENT_SIZE_SMALL"
    resilience_mode  = "STANDARD_RESILIENCE"

    software_config {
      image_version = "composer-3-airflow-2.11.1-build.4"

      airflow_config_overrides = {
        "scheduler-scheduler_zombie_task_threshold" = "1800"
      }

      pypi_packages = {}
      env_variables = {}
    }

    node_config {
      service_account = "653661849298-compute@developer.gserviceaccount.com"
    }

    workloads_config {
      scheduler {
        count      = 1
        cpu        = 0.5
        memory_gb  = 2
        storage_gb = 1
      }
      triggerer {
        count     = 1
        cpu       = 0.5
        memory_gb = 1
      }
      web_server {
        cpu        = 1
        memory_gb  = 4
        storage_gb = 1
      }
      worker {
        cpu        = 0.5
        memory_gb  = 2
        min_count  = 1
        max_count  = 3
        storage_gb = 10
      }
    }

    recovery_config {
      scheduled_snapshots_config {
        enabled                    = true
        snapshot_creation_schedule = "0 0 * * *"
        snapshot_location          = "gs://pr-bigdata-2026-data-mesh-wheelie"
        time_zone                  = "UTC+02"
      }
    }
  }
}

output "airflow_uri" {
  value = google_composer_environment.fleet_domain.config[0].airflow_uri
}

output "dag_gcs_prefix" {
  value = google_composer_environment.fleet_domain.config[0].dag_gcs_prefix
}

locals {
  # wyciąga nazwę bucketa z dag_gcs_prefix
  bucket_name = google_composer_environment.fleet_domain.storage_config[0].bucket
}

# DAG: setup venv
resource "google_storage_bucket_object" "dag_setup_venv" {
  name   = "dags/setup_dbt_venv.py"
  bucket = local.bucket_name
  source = "${path.module}/../dags/setup_dbt_venv.py"
}

# DAG: główny pipeline
resource "google_storage_bucket_object" "dag_main" {
  name   = "dags/fleet_domain_dbt.py"
  bucket = local.bucket_name
  source = "${path.module}/../dags/fleet_domain_dbt.py"
}

# cały projekt dbt
resource "google_storage_bucket_object" "dbt_project" {
  for_each = toset([
    for f in fileset("${path.module}/../dbt/fleet_domain", "**") : f
    if !startswith(f, "target/")
       && !startswith(f, "logs/")
       && !startswith(f, "dbt_packages/")
  ])
  name   = "dags/fleet_domain/${each.value}"
  bucket = local.bucket_name
  source = "${path.module}/../dbt/fleet_domain/${each.value}"
}

resource "google_data_catalog_taxonomy" "pricing" {
  project                = "pr-bigdata-2026-data-mesh"
  region                 = "europe-central2"
  display_name           = "fleet_pricing_taxonomy"
  activated_policy_types = ["FINE_GRAINED_ACCESS_CONTROL"]
}

resource "google_data_catalog_policy_tag" "confidential_pricing" {
  taxonomy     = google_data_catalog_taxonomy.pricing.id
  display_name = "confidential_pricing"
  description  = "Purchase and sell prices"
}

output "pricing_tag_id" {
  value = google_data_catalog_policy_tag.confidential_pricing.id
}

