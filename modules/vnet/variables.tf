variable "name" {
  description = "Name of the virtual network"
  type        = string
}

variable "location" {
  description = "Azure region for the virtual network"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the network in"
  type        = string
}

variable "address_space" {
  description = "Address ranges for the virtual network, e.g. [\"10.0.0.0/16\"]"
  type        = list(string)
}

variable "subnets" {
  description = "Subnets to create. Key = subnet name. Optional NSG rules and private endpoint network policies per subnet."
  type = map(object({
    address_prefixes                  = list(string)
    private_endpoint_network_policies = optional(string, "Disabled")
    nsg_rules = optional(list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_address_prefix      = string
      destination_address_prefix = optional(string, "*")
      source_port_range          = optional(string, "*")
      destination_port_range     = optional(string, "*")
    })), [])
  }))
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}