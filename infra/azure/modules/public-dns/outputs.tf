output "id" {
  description = "Azure resource ID of the public DNS zone."
  value       = azurerm_dns_zone.this.id
}

output "name" {
  value = azurerm_dns_zone.this.name
}

output "name_servers" {
  description = "Authoritative name servers to publish at the registrar or in the parent DNS zone."
  value       = azurerm_dns_zone.this.name_servers
}
