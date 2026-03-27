# This resource block creates two Azure Virtual Network named "HubVnet" and "SpokeVnet" 
resource "azurerm_virtual_network" "virtual_network" {
  for_each = var.vnets
  name = each.value.name
  resource_group_name = each.value.resource_group_name
  location = each.value.location
  address_space = each.value.address_space
  
}

# This resource block creates subnets within the virtual networks defined above
resource "azurerm_subnet" "subnets" {
  for_each = var.subnets
  name                 = each.value.subnet_name
  resource_group_name  = each.value.resource_group_name
  virtual_network_name = each.value.virtual_network_name
  address_prefixes     = each.value.address_prefixes
}


# This resource block creates a network security group with specific security rules for the "SpokeSubnet".
resource "azurerm_network_security_group" "nsg_subnet" {
  name                = "${azurerm_subnet.subnets["SpokeSubnet"].name}-nsg"
  location            = var.resource_location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "AllowRDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowSSH"
    priority                   = 101
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowICMP"
    priority                   = 102
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Icmp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

}

# This resource block associates the network security group with the "SpokeSubnet"
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  subnet_id                 = azurerm_subnet.subnets["SpokeSubnet"].id
  network_security_group_id = azurerm_network_security_group.nsg_subnet.id
}

#This resource block creates a peering connection between the "HubVnet" and "SpokeVnet" virtual networks
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                      = "hub-to-spoke-peering"
  resource_group_name       = azurerm_virtual_network.virtual_network["HubVnet"].resource_group_name
  virtual_network_name      = azurerm_virtual_network.virtual_network["HubVnet"].name
  remote_virtual_network_id = azurerm_virtual_network.virtual_network["SpokeVnet"].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                      = "spoke-to-hub-peering"
  resource_group_name       = azurerm_virtual_network.virtual_network["SpokeVnet"].resource_group_name
  virtual_network_name      = azurerm_virtual_network.virtual_network["SpokeVnet"].name
  remote_virtual_network_id = azurerm_virtual_network.virtual_network["HubVnet"].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}