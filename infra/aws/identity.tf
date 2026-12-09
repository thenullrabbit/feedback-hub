data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # GitHub includes the immutable owner and repository IDs in this repository’s OIDC subject.
  subject   = "repo:thenullrabbit@127251087/feedback-hub@1484660386:environment:azure"
  state_key = "feedback-hub/foundation/${var.azure_subscription_id}/terraform.tfstate"
}

module "ci_state" {
  source                = "./modules/state-access"
  bucket                = aws_s3_bucket.terraform_state.bucket
  state_key             = local.state_key
  subject               = local.subject
  existing_provider_arn = var.existing_github_oidc_provider_arn
}

module "azure_ci" {
  source              = "../azure/modules/github-oidc"
  architect_object_id = var.architect_object_id
  subject             = local.subject
}

resource "azurerm_resource_group" "foundation" {
  for_each = toset(["rg-connectivity-dev", "rg-feedbackhub-dev"])
  name     = each.key
  location = var.location
}

resource "azurerm_role_assignment" "ci_network" {
  for_each             = azurerm_resource_group.foundation
  scope                = each.value.id
  principal_id         = module.azure_ci.principal_id
  principal_type       = "ServicePrincipal"
  role_definition_name = "Network Contributor"
}

module "team" {
  source                  = "../azure/modules/identity"
  resource_group_id       = azurerm_resource_group.foundation["rg-feedbackhub-dev"].id
  developer_email         = var.developer_email
  devops_upn              = var.devops_upn
  devops_initial_password = var.devops_initial_password
}
