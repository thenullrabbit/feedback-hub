output "id" {
  description = "Azure resource ID of the private DNS zone."
  value       = azurerm_private_dns_zone.this.id
}

output "name" {
  value = azurerm_private_dns_zone.this.name
}
