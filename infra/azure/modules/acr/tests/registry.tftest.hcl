mock_provider "azurerm" {}

variables {
  tags                = { Application = "Example", Environment = "test", Owner = "Platform" }
  name                = "feedbackhubtest"
  resource_group_name = "rg-feedbackhub-test"
  location            = "eastus"
}

run "authenticated_basic_registry" {
  command = plan

  assert {
    condition = (
      azurerm_container_registry.this.name == var.name &&
      azurerm_container_registry.this.tags == var.tags &&
      azurerm_container_registry.this.resource_group_name == var.resource_group_name &&
      azurerm_container_registry.this.location == var.location &&
      azurerm_container_registry.this.sku == "Basic" &&
      !azurerm_container_registry.this.admin_enabled &&
      !azurerm_container_registry.this.anonymous_pull_enabled
    )
    error_message = "Expected an authenticated Basic registry in the supplied workload resource group and region."
  }
}

run "reject_invalid_registry_name" {
  command = plan

  variables { name = "registry-with-hyphens" }

  expect_failures = [var.name]
}
