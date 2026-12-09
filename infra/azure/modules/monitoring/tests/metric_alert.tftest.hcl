mock_provider "azurerm" {
  mock_resource "azurerm_monitor_action_group" {
    override_during = plan
    defaults = {
      id = "/subscriptions/00000000-0000-4000-8000-000000000001/resourceGroups/rg-test/providers/Microsoft.Insights/actionGroups/test-storage-email"
    }
  }
}

variables {
  tags                = { Application = "Example", Environment = "test", Owner = "Platform" }
  name                = "test-storage"
  short_name          = "storage"
  resource_group_name = "rg-test"
  target_resource_id  = "/subscriptions/00000000-0000-4000-8000-000000000001/resourceGroups/rg-test/providers/Microsoft.ContainerRegistry/registries/testregistry"
  email_address       = "operator@example.org"
  metric = {
    namespace   = "Microsoft.ContainerRegistry/registries"
    name        = "StorageUsed"
    threshold   = 8589934592
    frequency   = "PT30M"
    window_size = "PT1H"
  }
}

run "dormant_rule_and_email_group" {
  command = plan

  assert {
    condition     = azurerm_monitor_metric_alert.this.tags == var.tags && azurerm_monitor_action_group.email.tags == var.tags
    error_message = "The alert rule and its action group must use the owning workload's tags."
  }

  assert {
    condition     = !azurerm_monitor_metric_alert.this.enabled && !azurerm_monitor_action_group.email.enabled
    error_message = "The rule and email action group must both start disabled."
  }

  assert {
    condition = (
      one(azurerm_monitor_metric_alert.this.scopes) == var.target_resource_id &&
      azurerm_monitor_metric_alert.this.frequency == var.metric.frequency &&
      azurerm_monitor_metric_alert.this.window_size == var.metric.window_size &&
      one(azurerm_monitor_metric_alert.this.criteria).metric_namespace == var.metric.namespace &&
      one(azurerm_monitor_metric_alert.this.criteria).metric_name == var.metric.name &&
      one(azurerm_monitor_metric_alert.this.criteria).aggregation == "Average" &&
      one(azurerm_monitor_metric_alert.this.criteria).operator == "GreaterThanOrEqual" &&
      one(azurerm_monitor_metric_alert.this.criteria).threshold == var.metric.threshold &&
      length(one(azurerm_monitor_metric_alert.this.criteria).dimension) == 0
    )
    error_message = "The rule must use one static threshold on one metric and one resource with the configured timing."
  }

  assert {
    condition = (
      one(azurerm_monitor_metric_alert.this.action).action_group_id == azurerm_monitor_action_group.email.id &&
      one(azurerm_monitor_action_group.email.email_receiver).email_address == var.email_address &&
      one(azurerm_monitor_action_group.email.email_receiver).use_common_alert_schema
    )
    error_message = "The metric alert must reference the action group with the supplied email receiver."
  }
}

run "activate_rule_and_group_together" {
  command = plan

  variables { enabled = true }

  assert {
    condition     = azurerm_monitor_metric_alert.this.enabled && azurerm_monitor_action_group.email.enabled
    error_message = "Explicit activation must enable both the rule and its action group."
  }
}

run "reject_invalid_email" {
  command = plan

  variables { email_address = "invalid" }

  expect_failures = [var.email_address]
}
