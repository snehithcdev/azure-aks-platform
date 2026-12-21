locals {
  name_suffix = "${var.project}-${var.environment}"
}

# Resource group for shared services
resource "azurerm_resource_group" "shared" {
  name     = "rg-${var.project}-shared-${var.environment}"
  location = var.location
  tags     = var.tags
}

# Log Analytics workspace for central logging
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${local.name_suffix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.shared.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_analytics_retention_days
  tags                = var.tags
  daily_quota_gb      = var.log_analytics_daily_quota_gb
}
# Who is running Terraform (used for tenant ID and role assignment)
data "azurerm_client_config" "current" {}

# Random suffix - Key Vault names must be globally unique
resource "random_string" "kv_suffix" {
  length  = 4
  upper   = false
  special = false
}

# Key Vault for platform secrets
resource "azurerm_key_vault" "main" {
  #checkov:skip=CKV_AZURE_110:Lab vault; purge protection off so it can be destroyed and rebuilt. Enabled in prod.
  #checkov:skip=CKV_AZURE_42:Same as CKV_AZURE_110; soft delete is on (7 days). Purge protection enabled in prod.
  name                          = "kv-${local.name_suffix}-${random_string.kv_suffix.result}"
  location                      = var.location
  resource_group_name           = azurerm_resource_group.shared.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = 7
  purge_protection_enabled      = false
  public_network_access_enabled = false
  tags                          = var.tags
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
}

# Container registry for application images. Admin user disabled: Entra ID sign-in only.
resource "azurerm_container_registry" "main" {
  #checkov:skip=CKV_AZURE_139:Basic tier cannot disable public access (Premium only). Entra ID auth only, admin disabled. Prod: Premium + private endpoint.
  #checkov:skip=CKV_AZURE_237:Dedicated data endpoints are Premium only. Prod: Premium.
  #checkov:skip=CKV_AZURE_165:Geo-replication is Premium only; dev runs in a single region.
  #checkov:skip=CKV_AZURE_233:Zone redundancy is Premium only; not required for dev.
  #checkov:skip=CKV_AZURE_166:Quarantine is Premium only; images are scanned with Trivy in the pipeline before push.
  #checkov:skip=CKV_AZURE_164:Content trust/signing is Premium only; image signing planned for prod.
  #checkov:skip=CKV_AZURE_167:Retention policy is Premium only; dev cleanup via scheduled purge (follow-up).
  #checkov:skip=CKV_AZURE_163:Registry scanning needs Defender for Containers (paid); Trivy scans every image before push.
  name                = "acr${var.project}${var.environment}${random_string.kv_suffix.result}"
  resource_group_name = azurerm_resource_group.shared.name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
  tags                = var.tags
}

# Let the image pipeline push images to this registry (and nothing else)
resource "azurerm_role_assignment" "acr_push" {
  scope                = azurerm_container_registry.main.id
  role_definition_name = "AcrPush"
  principal_id         = var.acr_push_principal_id
}

# Let me manage secrets in the vault (data plane)
resource "azurerm_role_assignment" "kv_admin" {
  scope                = azurerm_key_vault.main.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.key_vault_admin_object_id
}

# Private DNS zone for Key Vault private endpoints
resource "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.shared.name
  tags                = var.tags
}

# Link the zone to the hub VNet so it can resolve Key Vault's private IP
resource "azurerm_private_dns_zone_virtual_network_link" "kv_hub" {
  name                  = "link-kv-hub"
  resource_group_name   = azurerm_resource_group.shared.name
  private_dns_zone_name = azurerm_private_dns_zone.kv.name
  virtual_network_id    = data.terraform_remote_state.network.outputs.hub_vnet_id
  tags                  = var.tags
}

# Link the zone to the spoke VNet (where AKS will run)
resource "azurerm_private_dns_zone_virtual_network_link" "kv_spoke" {
  name                  = "link-kv-spoke"
  resource_group_name   = azurerm_resource_group.shared.name
  private_dns_zone_name = azurerm_private_dns_zone.kv.name
  virtual_network_id    = data.terraform_remote_state.network.outputs.spoke_vnet_id
  tags                  = var.tags
}

# Private endpoint: gives Key Vault a private IP in the spoke's private endpoint subnet
resource "azurerm_private_endpoint" "kv" {
  count               = var.enable_kv_private_endpoint ? 1 : 0
  name                = "pe-${azurerm_key_vault.main.name}"
  location            = var.location
  resource_group_name = azurerm_resource_group.shared.name
  subnet_id           = data.terraform_remote_state.network.outputs.spoke_subnet_ids["snet-private-endpoints"]
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${azurerm_key_vault.main.name}"
    private_connection_resource_id = azurerm_key_vault.main.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.kv.id]
  }
}
moved {
  from = azurerm_private_endpoint.kv
  to   = azurerm_private_endpoint.kv[0]
}