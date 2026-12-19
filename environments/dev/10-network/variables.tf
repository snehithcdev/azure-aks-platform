variable "location" {
  description = "Azure region for the network resources"
  type        = string
}

variable "environment" {
  description = "Environment name, used in resource names"
  type        = string
}

variable "project" {
  description = "Short project name, used in resource names"
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

variable "hub_address_space" {
  description = "Address ranges for the hub VNet"
  type        = list(string)
}

variable "hub_subnets" {
  description = "Hub subnets. Key = subnet name, value = its address ranges."
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "spoke_address_space" {
  description = "Address ranges for the spoke VNet"
  type        = list(string)
}

variable "spoke_subnets" {
  description = "Spoke subnets. Key = subnet name, value = its address ranges."
  type = map(object({
    address_prefixes = list(string)
  }))
}