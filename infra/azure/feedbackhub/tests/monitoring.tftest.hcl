mock_provider "azurerm" {
  mock_resource "azurerm_container_registry" {
    override_during = plan
    defaults = {
      id = "/subscriptions/abcd1234-0000-4000-8000-000000000001/resourceGroups/rg-feedbackhub-dev/providers/Microsoft.ContainerRegistry/registries/acrfeedbackhubdevabcd1234"
    }
  }
}

variables {
  feedbackhub_subscription_id = "abcd1234-0000-4000-8000-000000000001"
}

run "omit_monitoring_by_default" {
  command = plan

  assert {
    condition     = length(module.acr_storage_alert) == 0
    error_message = "The default workload plan must omit the metric alert and email action group."
  }
}

run "configure_without_activating" {
  command = plan

  variables {
    enable_acr        = true
    acr_storage_alert = { email_address = "operator@example.org" }
  }

  assert {
    condition = (
      one(module.acr_storage_alert).target_resource_id == one(module.acr).id &&
      !one(module.acr_storage_alert).enabled
    )
    error_message = "Supplying only an email must target the workload registry and leave alert evaluation disabled."
  }
}
