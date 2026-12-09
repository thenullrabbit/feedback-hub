mock_provider "azurerm" {}

run "basic_hub_firewall" {
  command = plan
  variables {
    name                 = "fw-test"
    resource_group_name  = "rg-test"
    location             = "eastus"
    firewall_subnet_id   = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/hub/subnets/AzureFirewallSubnet"
    management_subnet_id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/hub/subnets/AzureFirewallManagementSubnet"
  }
  assert {
    condition = (
      azurerm_firewall.this.sku_tier == "Basic" && azurerm_firewall_policy.this.sku == "Basic" &&
      one(azurerm_firewall.this.ip_configuration).subnet_id == var.firewall_subnet_id &&
      one(azurerm_firewall.this.management_ip_configuration).subnet_id == var.management_subnet_id
    )
    error_message = "Expected a Basic firewall and policy with dedicated traffic and management subnets."
  }
}
