variable "resource_group_name" {
    type = string
    description = "name of the resource group"
}

variable "resource_location" {
    type = string
    description = "Location of the resource"
}

variable "vm_name" {
    type = string
    description = "Name of the virtual machine"
  
}

variable "subnet_id" {
    type = string
    description = "ID of the subnet"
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