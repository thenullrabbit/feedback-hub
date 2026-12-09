mock_provider "azurerm" {}
run "peerings" {
  command = plan
  assert {
    condition     = azurerm_virtual_network_peering.to_hub.virtual_network_name == "vnet-feedbackhub-dev" && azurerm_virtual_network_peering.to_workload.virtual_network_name == "vnet-connectivity-dev"
    error_message = "Expected reciprocal hub and workload peerings."
  }
}
