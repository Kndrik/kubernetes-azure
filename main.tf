# Configure the Azure provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0.2"
    }
  }

  # required_version = ">= 1.1.0"
}

provider "azurerm" {
  features {}
  subscription_id = "6b9318b1-2215-418a-b0fd-ba0832e9b333"
  # tenant_id = "901cb4ca-b862-4029-9306-e5cd0f6d9f86"
  skip_provider_registration = true
}

resource "azurerm_virtual_network" "main" {
  name = "cl-vnet"
  address_space = ["10.0.0.0/16"]
  location = "Spain Central"
  resource_group_name = "rg-group-039"
}

resource "azurerm_subnet" "internal" {
  name = "internal"
  resource_group_name = "rg-group-039"
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes = ["10.0.2.0/24"]
} 

resource "azurerm_network_interface" "main" {
  name = "cl-nic"
  location = "Spain Central"
  resource_group_name = "rg-group-039"

  ip_configuration {
    name = "testconfiguration1"
    subnet_id = azurerm_subnet.internal.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.main.id
  }
}

# resource "azurerm_subnet_network_security_group_association" "main" {
#   subnet_id                 = azurerm_subnet.internal.id
#   network_security_group_id = azurerm_network_security_group.main.id
# }

resource "azurerm_network_interface_security_group_association" "main" {
  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

resource "azurerm_virtual_machine" "main" {
  name ="cl-vm"
  location = "Spain Central"
  resource_group_name = "rg-group-039"
  network_interface_ids = [azurerm_network_interface.main.id]
  vm_size = "Standard_B2ls_v2"

    storage_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
  storage_os_disk {
    name              = "myosdisk1"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }
  os_profile {
    computer_name  = "hostname"
    admin_username = "testadmin"
    admin_password = "Password1234!"
  }
  os_profile_linux_config {
    disable_password_authentication = false
  }
  tags = {
    environment = "staging"
  }
}

resource "azurerm_public_ip" "main" {
  name                = "cl-public-ip"
  location            = "Spain Central"
  resource_group_name = "rg-group-039"
  allocation_method   = "Static"
}

resource "azurerm_network_security_group" "main" {
  name = "cl-security-group"
  location = "Spain Central"
  resource_group_name = "rg-group-039"

  security_rule {
    name                       = "SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}