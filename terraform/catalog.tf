resource "google_bigquery_datapolicy_data_policy" "mask_pricing" {
  project          = "pr-bigdata-2026-data-mesh"
  location         = "europe-central2"
  data_policy_id   = "mask_confidential_pricing"
  policy_tag       = google_data_catalog_policy_tag.confidential_pricing.name
  data_policy_type = "DATA_MASKING_POLICY"

  data_masking_policy {
    predefined_expression = "DEFAULT_MASKING_VALUE"
  }
}