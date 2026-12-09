mock_provider "aws" {}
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
    azure_subscription_id   = "00000000-0000-0000-0000-000000000001"
    architect_object_id     = "00000000-0000-0000-0000-000000000002"
    developer_email         = "developer@example.org"
    devops_upn              = "devops@example.onmicrosoft.com"
    devops_initial_password = "Mock-Only-Value-938!"
  }

  assert {
    condition = (
      toset(keys(azurerm_role_assignment.ci_network)) == toset(["rg-connectivity-dev", "rg-feedbackhub-dev"]) &&
      alltrue([for group, assignment in azurerm_role_assignment.ci_network :
        assignment.scope == "/subscriptions/${var.azure_subscription_id}/resourceGroups/${group}" &&
        assignment.principal_id == module.azure_ci.principal_id &&
        assignment.role_definition_name == "Network Contributor"
      ])
    )
    error_message = "Grant the CI service principal Network Contributor on each of the two foundation resource groups."
  }
}
