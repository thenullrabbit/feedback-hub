locals {
  tags = jsondecode(file("${path.module}/../dev-tags.json")).feedbackhub
}

data "azurerm_resource_group" "workload" {
  count = var.enable_acr ? 1 : 0
  name  = "rg-feedbackhub-dev"
}

module "acr" {
  source = "../modules/acr"
  count  = var.enable_acr ? 1 : 0

  name                = "acrfeedbackhubdev${substr(lower(var.feedbackhub_subscription_id), 0, 8)}"
  resource_group_name = data.azurerm_resource_group.workload[0].name
  location            = data.azurerm_resource_group.workload[0].location
  tags                = local.tags
}
