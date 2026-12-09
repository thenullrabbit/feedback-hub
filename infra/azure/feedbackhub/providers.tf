provider "azurerm" {
  features {}

  subscription_id                 = var.feedbackhub_subscription_id
  resource_provider_registrations = "none"
}
