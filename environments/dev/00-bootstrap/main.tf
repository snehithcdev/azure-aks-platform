# Who is running Terraform (your az login identity)
data "azurerm_client_config" "current" {}

# Random suffix - storage account names must be globally unique
resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

# Resource group for Terraform state
resource "azurerm_resource_group" "state" {
  name     = "rg-${var.project}-tfstate-${var.environment}"
  location = var.location
  tags     = var.tags
}

# Storage account that will hold state for every layer
resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV_AZURE_59:GitHub-hosted runners and engineers reach state over the internet; access is Entra ID only, shared keys disabled.
  #checkov:skip=CKV2_AZURE_33:Same as CKV_AZURE_59; private endpoint requires self-hosted runners (planned for prod).
  #checkov:skip=CKV_AZURE_206:Dev uses LRS to save cost; versioning and soft delete protect state. GRS/ZRS in prod.
  #checkov:skip=CKV_AZURE_33:Queue service is not used; this account stores Terraform state blobs only.
  #checkov:skip=CKV2_AZURE_1:Microsoft-managed keys are sufficient for dev state; customer-managed keys only if required by compliance.
  name                            = "st${var.project}tf${var.environment}${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

# Container (folder) where state files live
resource "azurerm_storage_container" "tfstate" {
  #checkov:skip=CKV2_AZURE_21:Blob read logging needs Log Analytics, which is created in a later layer. Follow-up item.
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# Give yourself permission to read/write state using your identity
resource "azurerm_role_assignment" "state_blob_contributor" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}