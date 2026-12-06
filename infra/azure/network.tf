resource "azurerm_virtual_network" "feedbackhub" {
  name                = "feedbackhub-vnet"
  location            = data.azurerm_resource_group.playground.location
  resource_group_name = data.azurerm_resource_group.playground.name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "feedbackhub" {
  name                 = "feedbackhub-subnet"
  resource_group_name  = data.azurerm_resource_group.playground.name
  virtual_network_name = azurerm_virtual_network.feedbackhub.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_network_security_group" "feedbackhub" {
  name                = "feedbackhub-nsg"
  location            = data.azurerm_resource_group.playground.location
  resource_group_name = data.azurerm_resource_group.playground.name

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
  location            = data.azurerm_resource_group.playground.location
  resource_group_name = data.azurerm_resource_group.playground.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "feedbackhub" {
  name                = "feedbackhub-nic"
  location            = data.azurerm_resource_group.playground.location
  resource_group_name = data.azurerm_resource_group.playground.name

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.feedbackhub.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.feedbackhub.id
  }
}