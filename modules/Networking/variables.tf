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

variable "resource_group_name" {
    type = string
    description = "name of the resource group"
}

variable "resource_location" {
    type = string
    description = "Location of the resource"
}