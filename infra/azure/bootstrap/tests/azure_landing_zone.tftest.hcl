mock_provider "azurerm" {}
mock_provider "azuread" {}

override_module {
  target          = module.feedbackhub_dev
  override_during = plan
  outputs         = { subscription_id = "bbbbbbbb-0000-4000-8000-000000000002" }
}

override_module {
  target          = module.helpdesk_dev
  override_during = plan
  outputs         = { subscription_id = "cccccccc-0000-4000-8000-000000000003" }
}

run "group_the_two_application_subscriptions" {
  command = plan

  variables {
    azure_subscription_id     = "aaaaaaaa-0000-4000-8000-000000000001"
    workload_billing_scope_id = "/providers/Microsoft.Billing/billingAccounts/test/billingProfiles/test/invoiceSections/test"
    architect_object_id       = "00000000-0000-4000-8000-000000000002"
    developer_email           = "developer@example.org"
    devops_upn                = "devops@example.onmicrosoft.com"
    devops_initial_password   = "Mock-Only-Value-938!"
  }

  assert {
    condition = module.workloads.subscription_ids == {
      feedbackhub-dev = "/subscriptions/${module.feedbackhub_dev.subscription_id}"
      helpdesk-dev    = "/subscriptions/${module.helpdesk_dev.subscription_id}"
    }
    error_message = "The architect bootstrap must associate exactly Feedback Hub Dev and Helpdesk Dev with Workloads."
  }
}
