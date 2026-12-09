output "private_ip_address" {
  description = "Next-hop address for spoke subnet routes."
  value       = azurerm_firewall.this.ip_configuration[0].private_ip_address
}
