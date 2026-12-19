terraform {
  backend "azurerm" {
    resource_group_name  = "rg-aksplat-tfstate-dev"
    storage_account_name = "staksplattfdev5ifcb1"
    container_name       = "tfstate"
    key                  = "dev/00-bootstrap.tfstate"
    use_azuread_auth     = true
  }
}