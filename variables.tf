variable "resource_group_name" {
    type = list(string)
    description = "name of the resource group"
}

variable "resource_location" {
    type = string
    description = "Location of the resource"
}


variable "vnets" {
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    address_space       = list(string)
  }))
}

variable "subnets" {
  type = map(object({
    subnet_name         = string
    resource_group_name = string
    virtual_network_name = string
    address_prefixes    = list(string)
  }))
}

variable "public_ip_name" {
    type = string
    description = "Name of the public ip"
}

variable "firewall_name" {
    type = string
    description = "Name of the firewall"
}

variable "routetable_name" {
    type = string
    description = "Name of the route table"
  
}

variable "vm_name" {
    type = string
    description = "Name of the virtual machine"
  
}

variable "vm_size" {
    type = string
    description = "Size of the virtual machine"
  
}

variable "admin_username" {
    type = string
    description = "Admin username for the virtual machine"
  
}

variable "admin_password" {
    type = string
    description = "Admin password for the virtual machine"
  
}
