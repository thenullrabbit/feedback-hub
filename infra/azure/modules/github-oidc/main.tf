terraform {
  required_providers {
    azuread = { source = "hashicorp/azuread" }
  }
}

resource "azuread_application_registration" "ci" {
  display_name = "feedback-hub"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [requested_access_token_version]
  }
}

resource "azuread_application_owner" "architect" {
  application_id  = azuread_application_registration.ci.id
  owner_object_id = var.architect_object_id
}

resource "azuread_service_principal" "ci" {
  client_id = azuread_application_registration.ci.client_id
  lifecycle {
    prevent_destroy = true
  }
}

resource "azuread_application_federated_identity_credential" "github" {
  application_id = azuread_application_registration.ci.id
  display_name   = "feedbackhub-github-azure"
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = var.subject
  audiences      = ["api://AzureADTokenExchange"]
}
