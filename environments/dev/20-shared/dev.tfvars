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