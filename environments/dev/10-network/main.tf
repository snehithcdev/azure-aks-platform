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

# Peering: hub -> spoke (lives on the hub VNet)
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                         = "peer-hub-to-spoke"
  resource_group_name          = azurerm_resource_group.network.name
  virtual_network_name         = module.hub.vnet_name
  remote_virtual_network_id    = module.spoke.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

# Peering: spoke -> hub (lives on the spoke VNet)
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                         = "peer-spoke-to-hub"
  resource_group_name          = azurerm_resource_group.network.name
  virtual_network_name         = module.spoke.vnet_name
  remote_virtual_network_id    = module.hub.vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
# Route table ownership moved to the routing layer. Stop managing it here, but do not destroy it.
removed {
  from = azurerm_route_table.spoke

  lifecycle {
    destroy = false
  }
}