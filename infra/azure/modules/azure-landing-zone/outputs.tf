output "id" {
  description = "Azure resource ID of the workloads management group."
  value       = azurerm_management_group.this.id
}

output "subscription_ids" {
  description = "Azure resource IDs of member subscriptions, keyed by workload alias."
  value = {
    for alias, membership in azurerm_management_group_subscription_association.workload :
    alias => membership.subscription_id
  }
}
