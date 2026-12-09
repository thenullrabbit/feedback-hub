mock_provider "azuread" {}

run "github_trust" {
  command = plan
  variables {
    architect_object_id = "00000000-0000-0000-0000-000000000001"
    subject             = "repo:example/project:environment:azure"
  }
  assert {
    condition = (
      azuread_application_owner.architect.owner_object_id == var.architect_object_id &&
      azuread_application_federated_identity_credential.github.issuer == "https://token.actions.githubusercontent.com" &&
      azuread_application_federated_identity_credential.github.subject == var.subject &&
      one(azuread_application_federated_identity_credential.github.audiences) == "api://AzureADTokenExchange"
    )
    error_message = "Expected architect ownership and GitHub federation scoped to the supplied subject and Azure audience."
  }
}
