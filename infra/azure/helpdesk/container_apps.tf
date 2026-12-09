module "smoke_test" {
  source = "../modules/container-apps"
  count  = var.enable_smoke_test ? 1 : 0

  resource_group_name = azurerm_resource_group.helpdesk[0].name
  location            = azurerm_resource_group.helpdesk[0].location
  environment_name    = "cae-helpdesk-dev"
  app_name            = "ca-helpdesk-smoke"
  image               = "mcr.microsoft.com/azuredocs/containerapps-helloworld@sha256:e9b3e7c34664c7cffd7144864b0e4eec369bfde80068f9095dc63b37058bec48"
  target_port         = 80
  tags                = azurerm_resource_group.helpdesk[0].tags
}
