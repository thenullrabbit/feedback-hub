resource "azurerm_virtual_network_peering" "to_workload" {
  name                      = "connectivity-to-workload"
  resource_group_name       = module.hub.group
  virtual_network_name      = module.hub.name
  remote_virtual_network_id = module.workload.id
}

resource "azurerm_virtual_network_peering" "to_hub" {
  name                      = "workload-to-connectivity"
  resource_group_name       = module.workload.group
  virtual_network_name      = module.workload.name
  remote_virtual_network_id = module.hub.id
  depends_on                = [azurerm_virtual_network_peering.to_workload]
}

resource "azurerm_virtual_network_peering" "hub_to_management" {
  name                      = "connectivity-to-management"
  resource_group_name       = module.hub.group
  virtual_network_name      = module.hub.name
  remote_virtual_network_id = module.management.id
  depends_on                = [azurerm_virtual_network_peering.to_hub]
}

resource "azurerm_virtual_network_peering" "management_to_hub" {
  name                      = "management-to-connectivity"
  resource_group_name       = module.management.group
  virtual_network_name      = module.management.name
  remote_virtual_network_id = module.hub.id
  depends_on                = [azurerm_virtual_network_peering.hub_to_management]
}
