resource "azurerm_linux_virtual_machine" "feedbackhub" {
  name                            = "feedbackhub-vm"
  location                        = data.azurerm_resource_group.playground.location
  resource_group_name             = data.azurerm_resource_group.playground.name
  size                            = "Standard_B2s"
  admin_username                  = "azureadmin"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.feedbackhub.id]

  admin_ssh_key {
    username   = "azureadmin"
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    name                 = "feedbackhub-os"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  custom_data = filebase64("${path.module}/cloud-init.yaml")

  boot_diagnostics {}

  depends_on = [
    azurerm_subnet_network_security_group_association.feedbackhub
  ]
}
