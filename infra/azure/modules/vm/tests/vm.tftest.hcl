mock_provider "azurerm" {
  mock_data "azurerm_resource_group" {
    defaults = { tags = { Application = "Example", Environment = "test", Owner = "Platform" } }
  }
}

variables {
  resource_group_name = "rg-test"
  ssh_source_cidr     = "192.0.2.1/32"
  ssh_public_key_path = "tests/fixtures/vm.pub"
}
run "restricted_ssh" {
  command = plan
  assert {
    condition = alltrue([
      for tags in [
        azurerm_linux_virtual_machine.feedbackhub.tags,
        azurerm_virtual_network.feedbackhub.tags,
        azurerm_network_security_group.feedbackhub.tags,
        azurerm_network_interface.feedbackhub.tags,
        azurerm_public_ip.feedbackhub.tags
      ] : tags == tomap({ Application = "Example", Environment = "test", Owner = "Platform" })
    ])
    error_message = "The VM and its taggable networking resources must copy the resource group tags."
  }
  assert {
    condition = (
      azurerm_linux_virtual_machine.feedbackhub.disable_password_authentication &&
      one(azurerm_network_security_group.feedbackhub.security_rule).source_address_prefix == var.ssh_source_cidr &&
      one(azurerm_network_security_group.feedbackhub.security_rule).destination_port_range == "22"
    )
    error_message = "SSH should be key-only and restricted to the configured host."
  }
}
run "reject_open_ssh" {
  command = plan
  variables { ssh_source_cidr = "0.0.0.0/0" }
  expect_failures = [var.ssh_source_cidr]
}
