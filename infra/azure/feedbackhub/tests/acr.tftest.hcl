mock_provider "azurerm" {}

run "plan_feedbackhub_registry" {
  command = plan

  variables {
    enable_acr                  = true
    feedbackhub_subscription_id = "ABCD1234-0000-4000-8000-000000000001"
  }

  assert {
    condition     = one(module.acr).name == "acrfeedbackhubdevabcd1234"
    error_message = "Expected a Feedback Hub Dev registry name with the workload subscription suffix."
  }
}

run "require_workload_subscription" {
  command = plan

  variables { feedbackhub_subscription_id = "" }

  expect_failures = [var.feedbackhub_subscription_id]
}

run "omit_registry_by_default" {
  command = plan

  variables { feedbackhub_subscription_id = "abcd1234-0000-4000-8000-000000000001" }

  assert {
    condition     = length(module.acr) == 0 && length(data.azurerm_resource_group.workload) == 0 && output.acr_login_server == null
    error_message = "Budget-only plans must omit the registry and its resource-group lookup."
  }
}
