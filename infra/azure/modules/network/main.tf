data "azurerm_resource_group" "this" {
  name = var.group
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  resource_group_name = data.azurerm_resource_group.this.name
  location            = data.azurerm_resource_group.this.location
  address_space       = [var.cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "this" {
  for_each             = var.subnets
  name                 = each.key
  address_prefixes     = [each.value]
  virtual_network_name = azurerm_virtual_network.this.name
  resource_group_name  = data.azurerm_resource_group.this.name
}
