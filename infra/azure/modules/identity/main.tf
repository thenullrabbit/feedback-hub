terraform {
  required_providers {
    azuread = {
      source = "hashicorp/azuread"
    }
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

# Portal onboarding owns invitation redemption and initial credentials.
data "azuread_user" "developer" {
  object_id = var.developer_object_id

  lifecycle {
    postcondition {
      condition     = self.user_type == "Guest"
      error_message = "The Developer object must be an Entra guest."
    }
  }
}

resource "azuread_user" "devops" {
  display_name        = "Feedback Hub DevOps Engineer"
  user_principal_name = var.devops_upn
  company_name        = "FeedbackHub"

  lifecycle {
    prevent_destroy = true
    postcondition {
      condition     = self.user_type == "Member"
      error_message = "The DevOps identity must be a tenant member."
    }
  }
}

# Grant each identity its role on the Feedback Hub resource group.
resource "azurerm_role_assignment" "team" {
  for_each = {
    developer = { role = "Reader", principal_id = data.azuread_user.developer.object_id }
    devops    = { role = "Contributor", principal_id = azuread_user.devops.object_id }
  }

  scope                = var.resource_group_id
  role_definition_name = each.value.role
  principal_id         = each.value.principal_id
  principal_type       = "User"
}
