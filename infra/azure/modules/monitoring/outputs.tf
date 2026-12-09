output "action_group_id" {
  value = azurerm_monitor_action_group.email.id
}

output "metric_alert_id" {
  value = azurerm_monitor_metric_alert.this.id
}

output "target_resource_id" {
  value = one(azurerm_monitor_metric_alert.this.scopes)
}

output "enabled" {
  value = azurerm_monitor_metric_alert.this.enabled
}
