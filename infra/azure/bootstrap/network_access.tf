resource "azurerm_resource_group" "foundation" {
  for_each = toset(["rg-connectivity-dev", "rg-feedbackhub-dev"])
  name     = each.key
  location = var.location
}

resource "azurerm_role_assignment" "ci_network" {
  for_each             = azurerm_resource_group.foundation
  scope                = each.value.id
  principal_id         = module.azure_ci.principal_id
  principal_type       = "ServicePrincipal"
  role_definition_name = "Network Contributor"
}
