# Identities used by GitHub Actions to reach Azure via OIDC (no secrets).

data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "cicd" {
  name     = "rg-${var.project}-cicd-${var.environment}"
  location = var.location
  tags     = var.tags
}

# --- Plan identity: read-only, used by pull requests and scheduled runs on main ---
resource "azurerm_user_assigned_identity" "github_plan" {
  name                = "id-${var.project}-github-plan-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.cicd.name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "github_pull_request" {
  name                      = "github-pull-request"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_plan.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_repository}:pull_request"
}

resource "azurerm_federated_identity_credential" "github_main" {
  name                      = "github-main-branch"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_plan.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_repository}:ref:refs/heads/main"
}

resource "azurerm_role_assignment" "plan_reader" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.github_plan.principal_id
}

resource "azurerm_role_assignment" "plan_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.github_plan.principal_id
}

# --- Apply identity: can change Azure, only from the approved "dev" environment ---
resource "azurerm_user_assigned_identity" "github_apply" {
  name                = "id-${var.project}-github-apply-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.cicd.name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "github_env_dev" {
  name                      = "github-environment-dev"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_apply.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_repository}:environment:dev"
}

resource "azurerm_role_assignment" "apply_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_user_assigned_identity.github_apply.principal_id
}

resource "azurerm_role_assignment" "apply_rbac_admin" {
  # The pipeline may only create or delete Key Vault Administrator and AcrPush assignments (never Owner, Contributor, etc.).
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azurerm_user_assigned_identity.github_apply.principal_id

  # The pipeline may only create or delete Key Vault Administrator assignments (never Owner, Contributor, etc.).
  condition_version = "2.0"
  condition         = <<-EOT
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'}))
      OR
      (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {00482a5a-887f-4fb3-b363-3b7fe8e74483, 8311e382-0749-4cb8-b61a-304f252e45ec})
      )
    AND
    (
      (!(ActionMatches{'Microsoft.Authorization/roleAssignments/delete'}))
      OR
      (@Resource[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {00482a5a-887f-4fb3-b363-3b7fe8e74483, 8311e382-0749-4cb8-b61a-304f252e45ec})
    )
  EOT
}

resource "azurerm_role_assignment" "apply_state" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.github_apply.principal_id
}

# --- Image identity: can only push images to ACR, only from runs on main ---
resource "azurerm_user_assigned_identity" "github_images" {
  name                = "id-${var.project}-github-images-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.cicd.name
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "github_images_main" {
  name                      = "github-main-branch"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_images.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  subject                   = "repo:${var.github_repository}:ref:refs/heads/main"
}