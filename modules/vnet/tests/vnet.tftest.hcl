# Unit tests for the vnet module. Uses a mock provider: no Azure resources, no sign-in needed.

mock_provider "azurerm" {}

# Sample inputs shared by every test below.
variables {
  name                = "vnet-test"
  location            = "eastus"
  resource_group_name = "rg-test"
  address_space       = ["10.50.0.0/16"]
  tags                = { environment = "test" }

  subnets = {
    "snet-app" = {
      address_prefixes = ["10.50.1.0/24"]
      nsg_rules = [
        {
          name                   = "allow-https"
          priority               = 100
          direction              = "Inbound"
          access                 = "Allow"
          protocol               = "Tcp"
          source_address_prefix  = "10.0.0.0/16"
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
    "snet-empty" = {
      address_prefixes = ["10.50.2.0/24"]
    }
  }
}

# Test 1: one subnet and one NSG per subnet, named correctly.
run "creates_one_subnet_and_nsg_per_subnet" {
  command = plan

  assert {
    condition     = length(azurerm_subnet.this) == 2
    error_message = "Expected 2 subnets."
  }

  assert {
    condition     = length(azurerm_network_security_group.this) == 2
    error_message = "Expected one NSG per subnet."
  }

  assert {
    condition     = azurerm_network_security_group.this["snet-app"].name == "nsg-vnet-test-snet-app"
    error_message = "NSG name does not follow the nsg-<vnet>-<subnet> pattern."
  }
}

# Test 2: rules come from the input, and optional fields get their defaults.
run "nsg_rules_and_defaults" {
  command = plan

  assert {
    condition     = length(azurerm_network_security_group.this["snet-app"].security_rule) == 2
    error_message = "snet-app should have exactly 2 NSG rules."
  }

  assert {
    condition     = contains([for r in azurerm_network_security_group.this["snet-app"].security_rule : r.name], "allow-https")
    error_message = "allow-https rule is missing from snet-app."
  }

   assert {
    condition     = length(var.subnets["snet-empty"].nsg_rules) == 0
    error_message = "nsg_rules should default to an empty list when not provided."
  }

  assert {
    condition     = azurerm_subnet.this["snet-empty"].private_endpoint_network_policies == "Disabled"
    error_message = "private_endpoint_network_policies should default to Disabled."
  }
}