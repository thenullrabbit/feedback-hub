mock_provider "azurerm" {}

variables {
  helpdesk_subscription_id = "00000000-0000-4000-8000-000000000003"
  budget_start_month       = "2026-12"
}

run "budget_only_by_default" {
  command = plan

  assert {
    condition = (
      one(module.budget).scope == "/subscriptions/${var.helpdesk_subscription_id}" &&
      length(azurerm_resource_group.helpdesk) == 0 &&
      length(module.smoke_test) == 0 &&
      output.smoke_test_url == null
    )
    error_message = "The initial plan must budget for Helpdesk Dev and omit the Container Apps trial."
  }
}

run "helpdesk_resource_group" {
  command = plan

  variables { enable_smoke_test = true }

  assert {
    condition = (
      one(azurerm_resource_group.helpdesk).name == "rg-helpdesk-dev" &&
      one(azurerm_resource_group.helpdesk).tags == tomap({ Application = "Helpdesk", Environment = "dev", Owner = "Helpdesk" }) &&
      one(azurerm_resource_group.helpdesk).location == "eastus" &&
      length(module.smoke_test) == 1
    )
    error_message = "The trial must use the dedicated Helpdesk Dev resource group in East US."
  }
}

run "require_explicit_subscription" {
  command = plan

  variables { helpdesk_subscription_id = "" }

  expect_failures = [var.helpdesk_subscription_id]
}
