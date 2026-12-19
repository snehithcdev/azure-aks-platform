output "resource_group_name" {
  description = "Resource group for network resources"
  value       = azurerm_resource_group.network.name
}

output "hub_vnet_id" {
  description = "ID of the hub VNet"
  value       = module.hub.vnet_id
}

output "hub_vnet_name" {
  description = "Name of the hub VNet"
  value       = module.hub.vnet_name
}

output "hub_subnet_ids" {
  description = "Map of hub subnet name to subnet ID"
  value       = module.hub.subnet_ids
}