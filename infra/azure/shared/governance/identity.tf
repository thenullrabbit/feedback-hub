module "team" {
  source                  = "../../modules/identity"
  resource_group_id       = azurerm_resource_group.dev["rg-feedbackhub-dev"].id
  developer_email         = var.developer_email
  devops_upn              = var.devops_upn
  devops_initial_password = var.devops_initial_password
}

resource "azurerm_role_assignment" "ci_network" {
  for_each             = azurerm_resource_group.dev
  scope                = each.value.id
  principal_id         = module.azure_ci.principal_id
  principal_type       = "ServicePrincipal"
  role_definition_name = "Network Contributor"
}
