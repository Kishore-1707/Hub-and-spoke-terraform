variable "public_ip_name" {
    type = string
    description = "Name of the public ip"
}

variable "resource_location" {
    type = string
    description = "Location of the resource"
}

variable "resource_group_name" {
    type = string
    description = "Name of the resource group"
}

variable "firewall_name" {
    type = string
    description = "Name of the firewall"
}

variable "subnet_id" {
    type = string
    description = "ID of the subnet where firewall will be deployed"
  
}

variable "routetable_name" {
    type = string
    description = "Name of the route table"
  
}

variable "spoke_subnetid" {
    type = string
    description = "ID of the spoke subnet to associate with route table"
  
}

variable "vm_private_ip" {
    type = string
    description = "Private IP of the VM in spoke subnet for DNAT rule"
  
}

variable "spoke_subnet_cidr" {
    type = string
    description = "CIDR of the spoke subnet for DNAT rule"
  
}