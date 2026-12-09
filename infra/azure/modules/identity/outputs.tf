output "principal_ids" {
  description = "Entra object IDs of the Feedback Hub team members by role."
  value = {
    developer = azuread_invitation.developer.user_id
    devops    = azuread_user.devops.object_id
  }
}
