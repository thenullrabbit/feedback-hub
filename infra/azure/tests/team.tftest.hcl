mock_provider "azuread" {
  mock_data "azuread_user" {
    defaults = { user_type = "Guest" }
  }
}
mock_provider "azurerm" {}

run "team_access" {
  module {
    source = "./modules/identity"
  }
  command = plan
  variables {
    resource_group_id   = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-feedbackhub-dev"
    developer_object_id = "00000000-0000-0000-0000-000000000002"
    devops_upn          = "devops@example.onmicrosoft.com"
  }
  assert {
    condition = (
      azurerm_role_assignment.team["developer"].role_definition_name == "Reader" &&
      azurerm_role_assignment.team["devops"].role_definition_name == "Contributor" &&
      azuread_user.devops.user_principal_name == var.devops_upn && azuread_user.devops.company_name == "FeedbackHub" &&
      data.azuread_user.developer.user_type == "Guest"
    )
    error_message = "Expected a Developer guest and a DevOps member with their agreed roles."
  }
}
