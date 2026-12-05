provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group assigned to the active playground."
}

data "azurerm_resource_group" "playground" {
  name = var.resource_group_name
}

output "resource_group_id" {
  value = data.azurerm_resource_group.playground.id
}