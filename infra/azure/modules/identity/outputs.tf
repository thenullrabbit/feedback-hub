output "principal_ids" {
  description = "Entra object IDs of the Feedback Hub team members by role."
  value = {
    developer = data.azuread_user.developer.object_id
    devops    = azuread_user.devops.object_id
  }
}
