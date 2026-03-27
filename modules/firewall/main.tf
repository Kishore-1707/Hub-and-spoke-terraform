# This Terraform configuration defines resources for an Azure Firewall setup, including a public IP, firewall policy, firewall instance, route table, and associated rules.

#This resource block creates a static public IP address for the Firewall.

resource "azurerm_public_ip" "firewall_publicip" {
  name                = var.public_ip_name
  location            = var.resource_location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# This resource block creates a Firewall Policy that can be associated with the Azure Firewall.
resource "azurerm_firewall_policy" "firewall_policy" {
  name                = "firewall-policy"
  resource_group_name = var.resource_group_name
  location            = var.resource_location
}

# This resource block creates an Azure Firewall instance, associating it with the previously created public IP and firewall policy.
resource "azurerm_firewall" "firewall" {
  name                = var.firewall_name
  location            = var.resource_location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"

  ip_configuration {
    name                 = "firewall-ip"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.firewall_publicip.id
  }

  firewall_policy_id = azurerm_firewall_policy.firewall_policy.id
  depends_on = [ azurerm_public_ip.firewall_publicip ]
}

# This resource block creates a route table that will be used to route traffic through the Azure Firewall.
resource "azurerm_route_table" "route_table" {
  name                          = var.routetable_name
  location                      = var.resource_location
  resource_group_name           = var.resource_group_name
}

# This resource block creates a route that directs all internet-bound traffic to the Azure Firewall as the next hop.
resource "azurerm_route" "internet_via_firewall" {
  name                   = "route-internet-via-firewall"
  resource_group_name    = var.resource_group_name
  route_table_name       = azurerm_route_table.route_table.name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = azurerm_firewall.firewall.ip_configuration[0].private_ip_address
  depends_on = [ azurerm_route_table.route_table]
}

# This resource block associates the route table with a specific subnet.
resource "azurerm_subnet_route_table_association" "rt_association" {
  subnet_id      = var.spoke_subnetid
  route_table_id = azurerm_route_table.route_table.id
  depends_on = [ azurerm_route_table.route_table] 
}

# This resource block defines a rule collection group for the firewall policy, includes NAT, network, and application rules.
resource "azurerm_firewall_policy_rule_collection_group" "hub_fw_rules" {
  name               = "rcg-hub-fw-rules"
  firewall_policy_id = azurerm_firewall_policy.firewall_policy.id
  priority           = 100 
  
  nat_rule_collection {
    name     = "dnat-to-spoke"
    priority = 100
    action   = "Dnat"

    rule {
      name                  = "dnat-rdp-to-vm"
      protocols             = ["TCP"]
      source_addresses      = ["0.0.0.0/0"]      
      destination_address   = azurerm_public_ip.firewall_publicip.ip_address
      destination_ports     = ["3389"]
      translated_address    = var.vm_private_ip
      translated_port       = "3389"
    }
  }
  network_rule_collection {
    name     = "net-outbound-baseline"
    priority = 200
    action   = "Allow"

    rule {
      name                  = "allow-dns-azure"
      protocols             = ["UDP"]
      source_addresses      = [var.spoke_subnet_cidr]
      destination_addresses = ["168.63.129.16"]
      destination_ports     = ["53"]
    }


  }

  application_rule_collection {
    name     = "allow-app-outbound"
    priority = 300
    action   = "Allow"
    rule {
      name = "allow-web-browsing"
      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = [var.spoke_subnet_cidr]
      destination_fqdns = ["www.google.com", "www.microsoft.com", "www.github.com"]
    }

    
    rule {
      name             = "google-translate-api"
      source_addresses = [var.spoke_subnet_cidr]

      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }

      destination_fqdns = [
        "translate.googleapis.com"
      ]
    }

    
    rule {
      name             = "google-translate-supporting"
      source_addresses = [var.spoke_subnet_cidr]

      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }

      destination_fqdns = [
        "*.google.com",
        "*.googleapis.com",
        "*.gstatic.com",
        "clients1.google.com",
        "clients2.google.com",
        "clients4.google.com",
        "*.ggpht.com"
      ]
    }



  }
}