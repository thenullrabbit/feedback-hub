mock_provider "azuread" {
  mock_data "azuread_user" {
    defaults = { user_type = "Guest" }
  }
}
variables {
  developer_object_id = "00000000-0000-0000-0000-000000000002"
  devops_upn          = "devops@example.onmicrosoft.com"
}
mock_provider "azurerm" {}
run "peerings" {
  command = plan
  assert {
    condition     = azurerm_virtual_network_peering.to_hub.virtual_network_name == "vnet-feedbackhub-dev" && azurerm_virtual_network_peering.to_workload.virtual_network_name == "vnet-connectivity-dev"
    error_message = "Expected reciprocal hub and workload peerings."
  }
}
