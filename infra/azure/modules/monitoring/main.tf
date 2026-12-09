resource "azurerm_monitor_action_group" "email" {
  name                = "${var.name}-email"
  resource_group_name = var.resource_group_name
  short_name          = var.short_name
  enabled             = var.enabled
  tags                = var.tags

  email_receiver {
    name                    = "operator"
    email_address           = var.email_address
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  scopes              = [var.target_resource_id]
  enabled             = var.enabled
  severity            = 2
  frequency           = var.metric.frequency
  window_size         = var.metric.window_size
  auto_mitigate       = true
  tags                = var.tags

  criteria {
    metric_namespace = var.metric.namespace
    metric_name      = var.metric.name
    aggregation      = "Average"
    operator         = "GreaterThanOrEqual"
    threshold        = var.metric.threshold
  }

  action {
    action_group_id = azurerm_monitor_action_group.email.id
  }
}
