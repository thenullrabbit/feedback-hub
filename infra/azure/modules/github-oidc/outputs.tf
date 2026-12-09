output "credential_id" { value = azuread_application_federated_identity_credential.github.id }

output "client_id" { value = azuread_application_registration.ci.client_id }

output "principal_id" { value = azuread_service_principal.ci.object_id }
