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
  description = "Subnets to create. Key = subnet name, value = its address ranges."
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}