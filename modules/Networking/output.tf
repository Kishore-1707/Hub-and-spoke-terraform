#This block gives the subnet id of the HubSubnet which will be used in the firewall module to associate the firewall with the HubSubnet.
output "firewall_subnetid" {
    value = azurerm_subnet.subnets["HubSubnet"].id
}

#This block gives the subnet id of the spokesubnet
output "spoke_subnetid" {
    value = azurerm_subnet.subnets["SpokeSubnet"].id
  
}

#This block gives the private ip of the spoke subnet
output "spoke_subnet_ip" {
    value       = azurerm_subnet.subnets["SpokeSubnet"].address_prefixes
    description = "Address prefix of the Spoke Subnet"
}

