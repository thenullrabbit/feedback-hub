provider "azurerm" {
  features {}

  subscription_id                 = var.helpdesk_subscription_id
  resource_provider_registrations = "none"
}
