location    = "eastus"
environment = "dev"
project     = "aksplat"

tags = {
  project     = "azure-aks-platform"
  environment = "dev"
  managed_by  = "terraform"
  layer       = "10-network"
}

hub_address_space = ["10.0.0.0/16"]

hub_subnets = {
  "snet-shared" = {
    address_prefixes = ["10.0.1.0/24"]
  }
}

spoke_address_space = ["10.1.0.0/16"]

spoke_subnets = {
  "snet-aks-nodes" = {
    address_prefixes = ["10.1.0.0/22"]
  }
  "snet-private-endpoints" = {
    address_prefixes = ["10.1.4.0/24"]
  }
}