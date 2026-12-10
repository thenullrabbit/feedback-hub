locals {
  dev_tags = jsondecode(file("${path.module}/../../dev-tags.json"))
}

resource "azurerm_resource_group" "dev" {
  for_each = {
    rg-connectivity-dev = local.dev_tags["connectivity"]
    rg-feedbackhub-dev  = local.dev_tags["feedbackhub"]
  }
  name     = each.key
  location = var.location
  tags     = each.value
}

moved {
  from = azurerm_resource_group.foundation
  to   = azurerm_resource_group.dev
}
