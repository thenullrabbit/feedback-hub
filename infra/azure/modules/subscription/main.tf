resource "azurerm_subscription" "this" {
  alias             = var.alias
  subscription_name = var.display_name
  billing_scope_id  = var.billing_scope_id
  workload          = "Production"
  tags              = var.tags

  lifecycle {
    prevent_destroy = true
  }
}
