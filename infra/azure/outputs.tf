output "resource_group_id" {
  value = data.azurerm_resource_group.playground.id
}

output "vm_public_ip" {
  value = azurerm_public_ip.feedbackhub.ip_address
}

output "vm_id" {
  value = azurerm_linux_virtual_machine.feedbackhub.id
}
