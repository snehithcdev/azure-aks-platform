locals {
  name_suffix = "${var.project}-${var.environment}"
}

# Resource group for all network resources
resource "azurerm_resource_group" "network" {
  name     = "rg-${var.project}-network-${var.environment}"
  location = var.location
  tags     = var.tags
}

# Hub VNet, built with the reusable vnet module
module "hub" {
  source = "../../../modules/vnet"

  name                = "vnet-${var.project}-hub-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.hub_address_space
  subnets             = var.hub_subnets
  tags                = var.tags
}

module "spoke" {
  source = "../../../modules/vnet"

  name                = "vnet-${var.project}-spoke-${var.environment}"
  location            = var.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.spoke_address_space
  subnets             = var.spoke_subnets
  tags                = var.tags
}