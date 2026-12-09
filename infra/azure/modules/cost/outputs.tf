output "id" {
  description = "Azure resource ID of the subscription budget."
  value       = azurerm_consumption_budget_subscription.this.id
}

output "scope" {
  description = "Subscription resource ID monitored by this budget."
  value       = azurerm_consumption_budget_subscription.this.subscription_id
}
