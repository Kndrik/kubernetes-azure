terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0.2"
    }
  }

  required_version = ">= 1.1.0"
}

provider "azurerm" {
  features {}
  subscription_id = "6b9318b1-2215-418a-b0fd-ba0832e9b333"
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
  name = "nic-k8s-control-plane"
  location = "Spain Central"
  resource_group_name = "rg-group-039"

  ip_configuration {
    name = "configuration1"
    subnet_id = azurerm_subnet.internal.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.main.id
  }
}

resource "azurerm_network_interface" "secondary" {
  name = "nic-k8s-worker"
  location = "Spain Central"
  resource_group_name = "rg-group-039"

  ip_configuration {
    name = "configuration2"
    subnet_id = azurerm_subnet.internal.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.secondary.id
  }
}


resource "azurerm_network_interface_security_group_association" "main" {
  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

resource "azurerm_network_interface_security_group_association" "secondary" {
  network_interface_id      = azurerm_network_interface.secondary.id
  network_security_group_id = azurerm_network_security_group.main.id
}

resource "azurerm_linux_virtual_machine" "main" {
  name = "cl-linux-vm-test-1"
  resource_group_name = "rg-group-039"
  location = "Spain Central"
  size = "Standard_B2ls_v2"
  admin_username = "adminuser"
  network_interface_ids = [azurerm_network_interface.main.id]
  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/id_rsa_azure.pub")
  }
  os_disk {
    caching = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb = 64
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_linux_virtual_machine" "secondary" {
  name = "cl-linux-vm-test-2"
  resource_group_name = "rg-group-039"
  location = "Spain Central"
  size = "Standard_B2ls_v2"
  admin_username = "adminuser"
  network_interface_ids = [azurerm_network_interface.secondary.id]
  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/id_rsa_azure.pub")
  }
  os_disk {
    caching = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}

resource "azurerm_public_ip" "main" {
  name                = "cl-public-ip-control-plane"
  location            = "Spain Central"
  resource_group_name = "rg-group-039"
  allocation_method   = "Static"
}

resource "azurerm_public_ip" "secondary" {
  name                = "cl-public-ip-worker"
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

  security_rule {
    name                       = "Kubernetes-API"
    priority                   = 1010
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "6443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Nginx-Ingress-Nodeport"
    priority                   = 1020
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "32555"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_container_registry" "acr" {
  name                = "clregistry039"
  resource_group_name = "rg-group-039"
  location            = "Spain Central"
  sku                 = "Standard"
  admin_enabled       = true
}
