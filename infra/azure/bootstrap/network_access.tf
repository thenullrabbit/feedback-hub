locals {
  dev_tags = jsondecode(file("${path.module}/../dev-tags.json"))
}

resource "azurerm_resource_group" "foundation" {
  for_each = {
    rg-connectivity-dev = local.dev_tags.connectivity
    rg-feedbackhub-dev  = local.dev_tags.feedbackhub
  }
  name     = each.key
  location = var.location
  tags     = each.value
}

resource "azurerm_role_assignment" "ci_network" {
  for_each             = azurerm_resource_group.foundation
  scope                = each.value.id
  principal_id         = module.azure_ci.principal_id
  principal_type       = "ServicePrincipal"
  role_definition_name = "Network Contributor"
}
