mock_provider "azurerm" {}
mock_provider "azuread" {}

override_module {
  target          = module.azure_ci
  override_during = plan
  outputs         = { principal_id = "00000000-0000-0000-0000-000000000004" }
}

override_resource {
  target          = azurerm_resource_group.foundation["rg-feedbackhub-dev"]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-feedbackhub-dev" }
}

override_resource {
  target          = azurerm_resource_group.foundation["rg-connectivity-dev"]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-connectivity-dev" }
}

run "ci_network_access" {
  command = plan
  variables {
    azure_subscription_id     = "00000000-0000-0000-0000-000000000001"
    workload_billing_scope_id = "/providers/Microsoft.Billing/billingAccounts/test/billingProfiles/test/invoiceSections/test"
    architect_object_id       = "00000000-0000-0000-0000-000000000002"
    developer_email           = "developer@example.org"
    devops_upn                = "devops@example.onmicrosoft.com"
    devops_initial_password   = "Mock-Only-Value-938!"
  }

  assert {
    condition = { for name, assignment in azurerm_role_assignment.ci_network : name => assignment.scope } == {
      rg-connectivity-dev = "/subscriptions/${var.azure_subscription_id}/resourceGroups/rg-connectivity-dev"
      rg-feedbackhub-dev  = "/subscriptions/${var.azure_subscription_id}/resourceGroups/rg-feedbackhub-dev"
    }
    error_message = "Expected exactly one CI assignment at each foundation resource group scope."
  }

  assert {
    condition     = toset(values(azurerm_role_assignment.ci_network)[*].principal_id) == toset([module.azure_ci.principal_id])
    error_message = "Both assignments must grant access to the Azure CI service principal."
  }

  assert {
    condition     = toset(values(azurerm_role_assignment.ci_network)[*].role_definition_name) == toset(["Network Contributor"])
    error_message = "Both assignments must grant the Network Contributor role."
  }

  assert {
    condition = (
      azurerm_resource_group.foundation["rg-connectivity-dev"].tags == tomap({ Application = "Connectivity", Environment = "dev", Owner = "Platform" }) &&
      azurerm_resource_group.foundation["rg-feedbackhub-dev"].tags == tomap({ Application = "Feedback Hub", Environment = "dev", Owner = "Feedback Hub" })
    )
    error_message = "Each resource group must identify its application, environment, and owning team."
  }
}
