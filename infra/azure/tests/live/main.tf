terraform {
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }
  }
}

variable "subscription_id" {
  type = string
}

locals {
  networks = {
    connectivity = { group = "rg-connectivity-dev", name = "vnet-connectivity-dev", cidr = "10.40.0.0/16" }
    workload     = { group = "rg-feedbackhub-dev", name = "vnet-feedbackhub-dev", cidr = "10.20.0.0/16" }
    management   = { group = "rg-connectivity-dev", name = "vnet-management-dev", cidr = "10.30.0.0/16" }
  }
}

data "azapi_resource" "vnet" {
  for_each               = local.networks
  type                   = "Microsoft.Network/virtualNetworks@2024-05-01"
  parent_id              = "/subscriptions/${var.subscription_id}/resourceGroups/${each.value.group}"
  name                   = each.value.name
  response_export_values = ["properties"]
}
