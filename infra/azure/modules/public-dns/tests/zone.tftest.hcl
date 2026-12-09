mock_provider "azurerm" {
  mock_resource "azurerm_dns_zone" {
    override_during = plan
    defaults = {
      name_servers = ["ns1.example.net", "ns2.example.net"]
    }
  }
}

variables {
  name                = "example.org"
  resource_group_name = "rg-dns-test"
  tags                = { Application = "Example", Environment = "test", Owner = "Platform" }
}

run "zone_and_delegation" {
  command = plan

  assert {
    condition = (
      output.name == var.name &&
      azurerm_dns_zone.this.resource_group_name == var.resource_group_name &&
      azurerm_dns_zone.this.tags == var.tags &&
      output.name_servers == toset(["ns1.example.net", "ns2.example.net"])
    )
    error_message = "The zone must use the supplied scope and tags and expose Azure's name servers for delegation."
  }

  assert {
    condition     = length(azurerm_dns_a_record.this) == 0 && length(azurerm_dns_cname_record.this) == 0
    error_message = "Creating a zone alone must leave optional record sets empty."
  }
}

run "public_records" {
  command = plan

  variables {
    a_records     = { "@" = { addresses = ["192.0.2.10", "192.0.2.11"], ttl = 60 } }
    cname_records = { www = { target = "example.org" } }
  }

  assert {
    condition = (
      azurerm_dns_a_record.this["@"].name == "@" &&
      azurerm_dns_a_record.this["@"].zone_name == var.name &&
      azurerm_dns_a_record.this["@"].resource_group_name == var.resource_group_name &&
      azurerm_dns_a_record.this["@"].records == var.a_records["@"].addresses &&
      azurerm_dns_a_record.this["@"].ttl == 60 &&
      azurerm_dns_a_record.this["@"].tags == var.tags
    )
    error_message = "The apex A record must contain both addresses in the requested zone with its configured TTL and tags."
  }

  assert {
    condition = (
      azurerm_dns_cname_record.this["www"].name == "www" &&
      azurerm_dns_cname_record.this["www"].zone_name == var.name &&
      azurerm_dns_cname_record.this["www"].resource_group_name == var.resource_group_name &&
      azurerm_dns_cname_record.this["www"].record == "example.org" &&
      azurerm_dns_cname_record.this["www"].ttl == 300 &&
      azurerm_dns_cname_record.this["www"].tags == var.tags
    )
    error_message = "The www CNAME must point to the supplied hostname in the requested zone with the default TTL and tags."
  }
}

run "reject_apex_cname" {
  command = plan

  variables { cname_records = { "@" = { target = "www.example.net" } } }

  expect_failures = [var.cname_records]
}

run "reject_conflicting_record_names" {
  command = plan

  variables {
    a_records     = { www = { addresses = ["192.0.2.10"] } }
    cname_records = { WWW = { target = "example.org" } }
  }

  expect_failures = [var.cname_records]
}
