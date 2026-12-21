location    = "eastus"
environment = "dev"
project     = "aksplat"

tags = {
  project     = "azure-aks-platform"
  environment = "dev"
  managed_by  = "terraform"
  layer       = "20-shared"
}

log_analytics_retention_days = 30
log_analytics_daily_quota_gb = 1
key_vault_admin_object_id    = "0e5104b1-d21c-4982-ba7d-0bbeffb28a4f"
acr_push_principal_id        = "dab5d0e6-70ab-4f80-b262-dc1a4c1da25b"