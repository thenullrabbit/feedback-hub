resource "azurerm_consumption_budget_subscription" "this" {
  name            = var.name
  subscription_id = "/subscriptions/${var.subscription_id}"
  amount          = var.monthly_amount
  time_grain      = "Monthly"

  time_period {
    start_date = "${var.start_month}-01T00:00:00Z"
  }

  dynamic "notification" {
    for_each = [
      { threshold_type = "Actual", threshold = 50 },
      { threshold_type = "Actual", threshold = 80 },
      { threshold_type = "Actual", threshold = 100 },
      { threshold_type = "Forecasted", threshold = 80 },
      { threshold_type = "Forecasted", threshold = 100 },
    ]
    content {
      threshold      = notification.value.threshold
      threshold_type = notification.value.threshold_type
      operator       = "GreaterThanOrEqualTo"
      contact_emails = var.alert_emails
      contact_roles  = length(var.alert_emails) == 0 ? ["Owner"] : []
      enabled        = true
    }
  }
}
