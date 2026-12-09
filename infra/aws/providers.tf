provider "aws" {}

provider "azurerm" {
  features {}
  subscription_id = var.azure_subscription_id

  # Disable automatic registration so the bootstrap explicitly controls which Azure services it registers.
  resource_provider_registrations = "none"
}

# Register Microsoft.Network once for the subscription so CI can create VNets and peerings in both resource groups.
resource "azurerm_resource_provider_registration" "network" {
  name = "Microsoft.Network"
}
