mock_provider "azurerm" {
  mock_resource "azurerm_private_dns_zone" {
    override_during = plan
    defaults = {
      id = "/subscriptions/00000000-0000-4000-8000-000000000001/resourceGroups/rg-dns-test/providers/Microsoft.Network/privateDnsZones/internal.example.org"
    }
  }
}

variables {
  name                = "internal.example.org"
  resource_group_name = "rg-dns-test"
  tags                = { Application = "Example", Environment = "test", Owner = "Platform" }
}

run "zone_without_links_or_records" {
  command = plan

  assert {
    condition = (
      output.name == var.name &&
      azurerm_private_dns_zone.this.resource_group_name == var.resource_group_name &&
      azurerm_private_dns_zone.this.tags == var.tags &&
      length(azurerm_private_dns_zone_virtual_network_link.this) == 0 &&
      length(azurerm_private_dns_a_record.this) == 0 &&
      length(azurerm_private_dns_cname_record.this) == 0
    )
    error_message = "An empty private zone must use the supplied scope and tags and have no links or record sets."
  }
}

run "link_networks_across_subscriptions" {
  command = plan

  variables {
    virtual_network_links = {
      management = {
        virtual_network_id = "/subscriptions/00000000-0000-4000-8000-000000000001/resourceGroups/rg-network-test/providers/Microsoft.Network/virtualNetworks/vnet-management"
      }
      application = {
        virtual_network_id   = "/subscriptions/00000000-0000-4000-8000-000000000002/resourceGroups/rg-app-test/providers/Microsoft.Network/virtualNetworks/vnet-app"
        registration_enabled = true
      }
    }
  }

  assert {
    condition = alltrue([
      for name, config in var.virtual_network_links : (
        azurerm_private_dns_zone_virtual_network_link.this[name].name == name &&
        azurerm_private_dns_zone_virtual_network_link.this[name].private_dns_zone_id == output.id &&
        azurerm_private_dns_zone_virtual_network_link.this[name].virtual_network_id == config.virtual_network_id &&
        azurerm_private_dns_zone_virtual_network_link.this[name].tags == var.tags
      )
    ])
    error_message = "Each named link must connect the requested VNet resource ID to the private zone."
  }

  assert {
    condition = (
      !azurerm_private_dns_zone_virtual_network_link.this["management"].registration_enabled &&
      azurerm_private_dns_zone_virtual_network_link.this["application"].registration_enabled
    )
    error_message = "VNet links must default to resolution only and enable VM registration only when requested."
  }
}

run "private_records" {
  command = plan

  variables {
    a_records     = { api = { addresses = ["10.20.1.10", "10.20.1.11"] } }
    cname_records = { web = { target = "api.internal.example.org", ttl = 60 } }
  }

  assert {
    condition = (
      azurerm_private_dns_a_record.this["api"].name == "api" &&
      azurerm_private_dns_a_record.this["api"].private_dns_zone_id == output.id &&
      azurerm_private_dns_a_record.this["api"].records == var.a_records["api"].addresses &&
      azurerm_private_dns_a_record.this["api"].ttl == 300 &&
      azurerm_private_dns_a_record.this["api"].tags == var.tags
    )
    error_message = "The private A record must contain both addresses with the default TTL and tags."
  }

  assert {
    condition = (
      azurerm_private_dns_cname_record.this["web"].name == "web" &&
      azurerm_private_dns_cname_record.this["web"].private_dns_zone_id == output.id &&
      azurerm_private_dns_cname_record.this["web"].record == "api.internal.example.org" &&
      azurerm_private_dns_cname_record.this["web"].ttl == 60 &&
      azurerm_private_dns_cname_record.this["web"].tags == var.tags
    )
    error_message = "The private CNAME must use the requested hostname, TTL, and tags in the private zone."
  }
}

run "reject_empty_address_set" {
  command = plan

  variables { a_records = { api = { addresses = [] } } }

  expect_failures = [var.a_records]
}
