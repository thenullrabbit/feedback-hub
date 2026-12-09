mock_provider "azurerm" {}

run "plan_subscription" {
  command = plan
  variables {
    tags             = { Application = "Example", Environment = "test", Owner = "Platform" }
    alias            = "example"
    display_name     = "Example Subscription"
    billing_scope_id = "/providers/Microsoft.Billing/billingAccounts/test/billingProfiles/test/invoiceSections/test"
  }

  assert {
    condition = (
      azurerm_subscription.this.alias == var.alias &&
      azurerm_subscription.this.tags == var.tags &&
      azurerm_subscription.this.subscription_name == var.display_name &&
      azurerm_subscription.this.billing_scope_id == var.billing_scope_id &&
      azurerm_subscription.this.workload == "Production"
    )
    error_message = "The plan must use the supplied alias, display name, and billing scope with the Production workload type."
  }
}
