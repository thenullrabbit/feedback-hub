module "azure_ci" {
  source              = "../modules/github-oidc"
  architect_object_id = var.architect_object_id
  subject             = "repo:thenullrabbit@127251087/feedback-hub@1484660386:environment:azure"
}

module "team" {
  source                  = "../modules/identity"
  resource_group_id       = azurerm_resource_group.foundation["rg-feedbackhub-dev"].id
  developer_email         = var.developer_email
  devops_upn              = var.devops_upn
  devops_initial_password = var.devops_initial_password
}
