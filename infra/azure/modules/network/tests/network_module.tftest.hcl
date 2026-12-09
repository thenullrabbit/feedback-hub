mock_provider "azurerm" {}

variables {
  tags  = { Application = "Example", Environment = "test", Owner = "Platform" }
  name  = "vnet-test"
  group = "rg-test"
  cidr  = "10.80.0.0/16"
}

run "empty_network" {
  command = plan
  assert {
    condition     = azurerm_virtual_network.this.tags == var.tags
    error_message = "The VNet must use the tags supplied by its owning scope."
  }
  assert {
    condition     = length(azurerm_subnet.this) == 0 && contains(azurerm_virtual_network.this.address_space, var.cidr)
    error_message = "An empty VNet must use the supplied CIDR and have no subnets."
  }
}

run "configured_subnet" {
  command = plan
  variables { subnets = { workload = "10.80.1.0/24" } }
  assert {
    condition     = azurerm_subnet.this["workload"].virtual_network_name == var.name && one(azurerm_subnet.this["workload"].address_prefixes) == var.subnets["workload"]
    error_message = "The workload subnet must use its configured prefix inside the requested network."
  }
}
