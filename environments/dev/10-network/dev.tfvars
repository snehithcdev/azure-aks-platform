location    = "eastus"
environment = "dev"
project     = "aksplat"

tags = {
  project     = "azure-aks-platform"
  environment = "dev"
  managed_by  = "terraform"
  layer       = "10-network"
}

hub_address_space   = ["10.0.0.0/16"]
spoke_address_space = ["10.1.0.0/16"]

hub_subnets = {
  "snet-shared" = {
    address_prefixes = ["10.0.1.0/24"]
    nsg_rules = [
      {
        name                   = "allow-spoke-https"
        priority               = 100
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.1.0.0/16"
        destination_port_range = "443"
      },
      {
        name                  = "deny-vnet-inbound"
        priority              = 4000
        direction             = "Inbound"
        access                = "Deny"
        protocol              = "*"
        source_address_prefix = "VirtualNetwork"
      }
    ]
  }
}

spoke_subnets = {
  "snet-aks-nodes" = {
    address_prefixes = ["10.1.0.0/22"]
    nsg_rules = [
      {
        name                  = "deny-internet-inbound"
        priority              = 4000
        direction             = "Inbound"
        access                = "Deny"
        protocol              = "*"
        source_address_prefix = "Internet"
      }
    ]
  }
  "snet-private-endpoints" = {
    address_prefixes                  = ["10.1.4.0/24"]
    private_endpoint_network_policies = "NetworkSecurityGroupEnabled"
    nsg_rules = [
      {
        name                   = "allow-aks-https"
        priority               = 100
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.1.0.0/22"
        destination_port_range = "443"
      },
      {
        name                   = "allow-hub-shared-https"
        priority               = 110
        direction              = "Inbound"
        access                 = "Allow"
        protocol               = "Tcp"
        source_address_prefix  = "10.0.1.0/24"
        destination_port_range = "443"
      },
      {
        name                  = "deny-vnet-inbound"
        priority              = 4000
        direction             = "Inbound"
        access                = "Deny"
        protocol              = "*"
        source_address_prefix = "VirtualNetwork"
      }
    ]
  }
}