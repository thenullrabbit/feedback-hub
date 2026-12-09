mock_provider "azurerm" {}

variables { feedbackhub_subscription_id = "00000000-0000-4000-8000-000000000003" }

run "omit_budget_until_configured" {
  command = plan

  assert {
    condition     = length(module.budget) == 0
    error_message = "The workload budget must wait for an explicit start month."
  }
}

run "budget_in_workload_subscription" {
  command = plan

  variables { budget_start_month = "2026-12" }

  assert {
    condition     = one(module.budget).scope == "/subscriptions/${var.feedbackhub_subscription_id}" && var.monthly_budget == 10
    error_message = "The monthly budget must default to 10 and target this workload subscription."
  }
}
