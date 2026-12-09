output "name" {
  value = azurerm_container_registry.this.name
}

output "id" {
  description = "Registry scope for publisher and image-pull role assignments."
  value       = azurerm_container_registry.this.id
}

output "login_server" {
  description = "Registry hostname used in image references."
  value       = azurerm_container_registry.this.login_server
}
