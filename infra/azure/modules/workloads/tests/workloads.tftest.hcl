mock_provider "azurerm" {
  mock_resource "azurerm_management_group" {
    override_during = plan
    defaults = {
      id = "/providers/Microsoft.Management/managementGroups/workloads"
    }
  }

  mock_resource "azurerm_policy_definition" {
    override_during = plan
    defaults = {
      id = "/providers/Microsoft.Management/managementGroups/workloads/providers/Microsoft.Authorization/policyDefinitions/audit-missing-owner"
    }
  }
}

variables {
  name                         = "workloads"
  display_name                 = "Workloads"
  connectivity_subscription_id = "aaaaaaaa-0000-4000-8000-000000000001"
  workload_subscription_ids = {
    feedbackhub-dev = "bbbbbbbb-0000-4000-8000-000000000002"
    helpdesk-dev    = "cccccccc-0000-4000-8000-000000000003"
  }
}

run "associate_workload_subscriptions" {
  command = plan

  assert {
    condition = (
      azurerm_management_group.this.name == var.name &&
      azurerm_management_group.this.display_name == var.display_name &&
      output.subscription_ids == { for alias, uuid in var.workload_subscription_ids : alias => "/subscriptions/${uuid}" } &&
      alltrue([for member in azurerm_management_group_subscription_association.workload : member.management_group_id == output.id])
    )
    error_message = "The workload subscriptions must be children of the same Workloads management group."
  }
}

run "audit_missing_owner" {
  command = plan

  assert {
    condition = (
      azurerm_policy_definition.owner_tag.mode == "All" &&
      jsondecode(azurerm_policy_definition.owner_tag.policy_rule).then == { effect = "audit" } &&
      length(jsondecode(azurerm_policy_definition.owner_tag.policy_rule).if.allOf) == 2 &&
      jsondecode(azurerm_policy_definition.owner_tag.policy_rule).if.allOf[0].field == "type" &&
      jsondecode(azurerm_policy_definition.owner_tag.policy_rule).if.allOf[1] == { field = "tags['Owner']", exists = "false" }
    )
    error_message = "The policy must audit the absence of Owner on the selected resource types."
  }

  assert {
    condition = (
      alltrue([for resource_type in ["Microsoft.Resources/subscriptions", "Microsoft.Resources/subscriptions/resourceGroups", "Microsoft.ContainerRegistry/registries"] :
        contains(jsondecode(azurerm_policy_definition.owner_tag.policy_rule).if.allOf[0].in, resource_type)
      ]) &&
      !contains(jsondecode(azurerm_policy_definition.owner_tag.policy_rule).if.allOf[0].in, "Microsoft.Network/virtualNetworks/subnets")
    )
    error_message = "The audit must include subscriptions, groups and taggable workload resources and skip subnets."
  }

  assert {
    condition = (
      azurerm_policy_definition.owner_tag.management_group_id == output.id &&
      azurerm_management_group_policy_assignment.owner_tag.management_group_id == output.id &&
      azurerm_management_group_policy_assignment.owner_tag.policy_definition_id == azurerm_policy_definition.owner_tag.id
    )
    error_message = "Both the definition and its assignment must be scoped to Workloads."
  }
}

run "reject_connectivity_subscription" {
  command = plan

  variables {
    workload_subscription_ids = { mistaken-alias = "AAAAAAAA-0000-4000-8000-000000000001" }
  }

  expect_failures = [azurerm_management_group_subscription_association.workload["mistaken-alias"]]
}
