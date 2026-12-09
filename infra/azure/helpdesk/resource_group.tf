resource "azurerm_resource_group" "helpdesk" {
  count = var.enable_smoke_test ? 1 : 0

  name     = "rg-helpdesk-dev"
  location = "eastus"
  tags     = jsondecode(file("${path.module}/../dev-tags.json")).helpdesk
}
