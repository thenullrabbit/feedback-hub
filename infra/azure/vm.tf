resource "azurerm_linux_virtual_machine" "lab" {
  name                            = "feedbackhub-vm"
  location                        = data.azurerm_resource_group.playground.location
  resource_group_name             = data.azurerm_resource_group.playground.name
  size                            = "Standard_B2s"
  admin_username                  = "labadmin"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.lab.id]

  admin_ssh_key {
    username   = "labadmin"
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
    azurerm_subnet_network_security_group_association.lab
  ]
}

output "vm_public_ip" {
  value = azurerm_public_ip.lab.ip_address
}

output "vm_id" {
  value = azurerm_linux_virtual_machine.lab.id
}