data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "feedbackhub" {
  name                = "feedbackhub-vnet"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  address_space       = ["10.20.0.0/16"]
  tags                = data.azurerm_resource_group.existing.tags
}

resource "azurerm_subnet" "feedbackhub" {
  name                 = "feedbackhub-subnet"
  resource_group_name  = data.azurerm_resource_group.existing.name
  virtual_network_name = azurerm_virtual_network.feedbackhub.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_network_security_group" "feedbackhub" {
  name                = "feedbackhub-nsg"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = data.azurerm_resource_group.existing.tags

  security_rule {
    name                       = "SSHFromMyIP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "feedbackhub" {
  subnet_id                 = azurerm_subnet.feedbackhub.id
  network_security_group_id = azurerm_network_security_group.feedbackhub.id
}

resource "azurerm_public_ip" "feedbackhub" {
  name                = "feedbackhub-public-ip"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = data.azurerm_resource_group.existing.tags
}

resource "azurerm_network_interface" "feedbackhub" {
  name                = "feedbackhub-nic"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  tags                = data.azurerm_resource_group.existing.tags

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.feedbackhub.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.feedbackhub.id
  }
}

resource "azurerm_linux_virtual_machine" "feedbackhub" {
  name                            = "feedbackhub-vm"
  location                        = data.azurerm_resource_group.existing.location
  resource_group_name             = data.azurerm_resource_group.existing.name
  size                            = "Standard_B2s"
  admin_username                  = "azureadmin"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.feedbackhub.id]
  tags                            = data.azurerm_resource_group.existing.tags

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
