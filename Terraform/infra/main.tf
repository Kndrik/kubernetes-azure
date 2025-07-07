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
  subscription_id           = "6b9318b1-2215-418a-b0fd-ba0832e9b333"
  skip_provider_registration = true
}

resource "azurerm_network_security_group" "kubernetes" {
  name                = "nsg-kubernetes"
  location            = "Spain Central"
  resource_group_name = "rg-group-039"

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

data "azurerm_network_interface" "kub_001" {
  name                = "nic-k8s-control-plane"
  resource_group_name = "rg-group-039"
}

data "azurerm_network_interface" "kub_002" {
  name                = "nic-k8s-worker"
  resource_group_name = "rg-group-039"
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc_kub_001" {
  network_interface_id      = data.azurerm_network_interface.kub_001.id
  network_security_group_id = azurerm_network_security_group.kubernetes.id
}

resource "azurerm_network_interface_security_group_association" "nsg_assoc_kub_002" {
  network_interface_id      = data.azurerm_network_interface.kub_002.id
  network_security_group_id = azurerm_network_security_group.kubernetes.id
}
