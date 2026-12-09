resource "azurerm_management_group" "this" {
  name         = var.name
  display_name = var.display_name
}

resource "azurerm_management_group_subscription_association" "workload" {
  for_each = var.workload_subscription_ids

  management_group_id = azurerm_management_group.this.id
  subscription_id     = "/subscriptions/${each.value}"

  lifecycle {
    precondition {
      condition     = lower(each.value) != lower(var.connectivity_subscription_id)
      error_message = "The shared Connectivity subscription must stay outside the workloads management group."
    }
  }
}

resource "azurerm_policy_definition" "owner_tag" {
  name                = "audit-missing-owner"
  display_name        = "Audit missing Owner tags"
  description         = "Report workload subscriptions, resource groups, and supported project resources missing the Owner tag."
  policy_type         = "Custom"
  mode                = "All"
  management_group_id = azurerm_management_group.this.id

  policy_rule = jsonencode({
    if = {
      allOf = [
        # All mode includes subscriptions and resource groups. Limit evaluation to ARM types with resource tags.
        {
          field = "type"
          in = [
            "Microsoft.Resources/subscriptions",
            "Microsoft.Resources/subscriptions/resourceGroups",
            "Microsoft.App/containerApps",
            "Microsoft.App/managedEnvironments",
            "Microsoft.Compute/virtualMachines",
            "Microsoft.ContainerRegistry/registries",
            "Microsoft.Insights/actionGroups",
            "Microsoft.Insights/metricAlerts",
            "Microsoft.Network/azureFirewalls",
            "Microsoft.Network/dnsZones",
            "Microsoft.Network/firewallPolicies",
            "Microsoft.Network/networkInterfaces",
            "Microsoft.Network/networkSecurityGroups",
            "Microsoft.Network/privateDnsZones",
            "Microsoft.Network/privateDnsZones/virtualNetworkLinks",
            "Microsoft.Network/publicIPAddresses",
            "Microsoft.Network/virtualNetworks",
          ]
        },
        { field = "tags['Owner']", exists = "false" }
      ]
    }
    then = { effect = "audit" }
  })
}

resource "azurerm_management_group_policy_assignment" "owner_tag" {
  name                 = "audit-missing-owner"
  display_name         = azurerm_policy_definition.owner_tag.display_name
  management_group_id  = azurerm_management_group.this.id
  policy_definition_id = azurerm_policy_definition.owner_tag.id
}
