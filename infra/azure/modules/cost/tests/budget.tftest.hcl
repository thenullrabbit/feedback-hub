mock_provider "azurerm" {}

variables {
  name            = "example-monthly"
  subscription_id = "00000000-0000-4000-8000-000000000001"
  monthly_amount  = 25
  start_month     = "2026-12"
}

run "monthly_subscription_budget" {
  command = plan

  assert {
    condition = (
      azurerm_consumption_budget_subscription.this.subscription_id == "/subscriptions/${var.subscription_id}" &&
      azurerm_consumption_budget_subscription.this.amount == var.monthly_amount &&
      azurerm_consumption_budget_subscription.this.time_grain == "Monthly" &&
      length(azurerm_consumption_budget_subscription.this.filter) == 0 &&
      one(azurerm_consumption_budget_subscription.this.time_period).start_date == "2026-12-01T00:00:00Z"
    )
    error_message = "The budget must track the supplied amount on the selected subscription and start month."
  }
}

run "actual_and_forecast_alerts" {
  command = plan

  assert {
    condition = (
      length(azurerm_consumption_budget_subscription.this.notification) == 5 &&
      toset([
        for alert in azurerm_consumption_budget_subscription.this.notification : alert.threshold
        if alert.threshold_type == "Actual"
      ]) == toset([50, 80, 100]) &&
      toset([
        for alert in azurerm_consumption_budget_subscription.this.notification : alert.threshold
        if alert.threshold_type == "Forecasted"
      ]) == toset([80, 100])
    )
    error_message = "Expected actual-spend thresholds of 50%, 80%, and 100% and forecast thresholds of 80% and 100%."
  }

  assert {
    condition = alltrue([
      for alert in azurerm_consumption_budget_subscription.this.notification : (
        alert.enabled && alert.operator == "GreaterThanOrEqualTo" &&
        toset(alert.contact_roles) == toset(["Owner"]) && length(alert.contact_emails) == 0
      )
    ])
    error_message = "Every threshold must be enabled and notify subscription Owners by default when costs reach or exceed it."
  }
}

run "email_configured_recipients" {
  command = plan

  variables { alert_emails = ["architect@example.org", "devops@example.org"] }

  assert {
    condition = alltrue([
      for alert in azurerm_consumption_budget_subscription.this.notification :
      toset(alert.contact_emails) == var.alert_emails && length(alert.contact_roles) == 0
    ])
    error_message = "Every threshold must notify the configured email recipients."
  }
}

run "reject_zero_amount" {
  command = plan

  variables { monthly_amount = 0 }

  expect_failures = [var.monthly_amount]
}

run "reject_invalid_month" {
  command = plan

  variables { start_month = "2026-13" }

  expect_failures = [var.start_month]
}
