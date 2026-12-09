output "id" { value = azurerm_virtual_network.this.id }

output "name" { value = azurerm_virtual_network.this.name }

output "group" { value = data.azurerm_resource_group.this.name }

output "resource_group_id" { value = data.azurerm_resource_group.this.id }
