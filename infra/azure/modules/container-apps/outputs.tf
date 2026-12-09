output "url" {
  description = "Stable HTTPS endpoint across revisions."
  value       = "https://${one(azurerm_container_app.this.ingress).fqdn}"
}
