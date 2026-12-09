provider "azurerm" {
  features {}

  subscription_id                 = var.helpdesk_subscription_id
  resource_provider_registrations = "none"
  resource_providers_to_register  = var.enable_smoke_test ? ["Microsoft.App", "Microsoft.OperationalInsights"] : []
}
