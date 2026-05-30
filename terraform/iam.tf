resource "google_data_catalog_taxonomy_iam_member" "sa_fine_grained" {
  taxonomy = google_data_catalog_taxonomy.pricing.id
  role     = "roles/datacatalog.categoryFineGrainedReader"
  member   = "serviceAccount:fleet-domain@pr-bigdata-2026-data-mesh.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "sa_datacatalog_viewer" {
  project = "pr-bigdata-2026-data-mesh"
  role    = "roles/datacatalog.viewer"
  member  = "serviceAccount:fleet-domain@pr-bigdata-2026-data-mesh.iam.gserviceaccount.com"
}

locals {
  car_catalog_readers = [
    "serviceAccount:getter@data-mesh-pk.iam.gserviceaccount.com",
    "user:kopiamu@gmail.com",
    "serviceAccount:crm-sa@bw-bigdata-2026-data-mesh.iam.gserviceaccount.com",
    "user:u4074520956@gmail.com",
  ]
}

resource "google_bigquery_table_iam_member" "car_catalog_readers" {
  for_each   = toset(local.car_catalog_readers)
  project    = "pr-bigdata-2026-data-mesh"
  dataset_id = "fleet_domain_data_products"
  table_id   = "dp_car_catalog"
  role       = "roles/bigquery.dataViewer"
  member     = each.value
}

resource "google_bigquery_datapolicy_data_policy_iam_member" "masked_readers" {
  for_each       = toset(local.car_catalog_readers)
  project        = "pr-bigdata-2026-data-mesh"
  location       = "europe-central2"
  data_policy_id = google_bigquery_datapolicy_data_policy.mask_pricing.data_policy_id
  role           = "roles/bigquerydatapolicy.maskedReader"
  member         = each.value
}