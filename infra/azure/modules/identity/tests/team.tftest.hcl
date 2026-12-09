mock_provider "azuread" {}
mock_provider "azurerm" {}

override_resource {
  target          = azuread_invitation.developer
  override_during = plan
  values          = { user_id = "00000000-0000-0000-0000-000000000002" }
}

override_resource {
  target          = azuread_user.devops
  override_during = plan
  values          = { object_id = "00000000-0000-0000-0000-000000000003", user_type = "Member" }
}

run "team_access" {
  command = plan
  variables {
    resource_group_id       = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-feedbackhub-dev"
    developer_email         = "dev@example.org"
    devops_initial_password = "Mock-Only-Value-938!"
    devops_upn              = "devops@example.onmicrosoft.com"
  }
  assert {
    condition = (
      azurerm_role_assignment.team["developer"].role_definition_name == "Reader" &&
      azurerm_role_assignment.team["devops"].role_definition_name == "Contributor" &&
      alltrue([for assignment in azurerm_role_assignment.team : assignment.scope == var.resource_group_id]) &&
      azuread_user.devops.user_principal_name == var.devops_upn && azuread_user.devops.company_name == "FeedbackHub" &&
      azuread_invitation.developer.user_type == "Guest"
    )
    error_message = "Expected a Developer guest and a DevOps member with their agreed roles."
  }
  assert {
    condition = (
      azurerm_role_assignment.team["developer"].principal_id == azuread_invitation.developer.user_id &&
      azurerm_role_assignment.team["devops"].principal_id == azuread_user.devops.object_id
    )
    error_message = "Reader must go to the invited developer and Contributor to the DevOps member."
  }
}
