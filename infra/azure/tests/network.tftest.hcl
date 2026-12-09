mock_provider "azurerm" {}

override_resource {
  target          = module.hub.azurerm_virtual_network.this
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-connectivity-dev/providers/Microsoft.Network/virtualNetworks/vnet-connectivity-dev" }
}

override_resource {
  target          = module.workload.azurerm_virtual_network.this
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-feedbackhub-dev/providers/Microsoft.Network/virtualNetworks/vnet-feedbackhub-dev" }
}

override_resource {
  target          = module.management.azurerm_virtual_network.this
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-connectivity-dev/providers/Microsoft.Network/virtualNetworks/vnet-management-dev" }
}

run "peerings" {
  command = plan

  assert {
    condition = (
      azurerm_virtual_network_peering.to_workload.virtual_network_name == "vnet-connectivity-dev" &&
      azurerm_virtual_network_peering.to_workload.remote_virtual_network_id == module.workload.id
    )
    error_message = "Expected the hub VNet to peer with the workload VNet."
  }

  assert {
    condition = (
      azurerm_virtual_network_peering.to_hub.virtual_network_name == "vnet-feedbackhub-dev" &&
      azurerm_virtual_network_peering.to_hub.remote_virtual_network_id == module.hub.id
    )
    error_message = "Expected the workload VNet to peer with the hub VNet."
  }

  assert {
    condition = (
      azurerm_virtual_network_peering.hub_to_management.virtual_network_name == "vnet-connectivity-dev" &&
      azurerm_virtual_network_peering.hub_to_management.remote_virtual_network_id == module.management.id
    )
    error_message = "Expected the hub VNet to peer with the management VNet."
  }

  assert {
    condition = (
      azurerm_virtual_network_peering.management_to_hub.virtual_network_name == "vnet-management-dev" &&
      azurerm_virtual_network_peering.management_to_hub.remote_virtual_network_id == module.hub.id
    )
    error_message = "Expected the management VNet to peer with the hub VNet."
  }
}
