module "resource_group" {
    source = "./modules/resource_grp"
    resource_group_name = var.resource_group_name
    resource_location = var.resource_location
  
}

module "virtual_network" {
    source = "./modules/Networking"
    vnets = var.vnets
    subnets = var.subnets 
    resource_group_name = var.resource_group_name[1]
    resource_location = var.resource_location
    depends_on = [ module.resource_group ]
}

module "firewall" {
    source = "./modules/firewall"
    firewall_name = var.firewall_name
    public_ip_name = var.public_ip_name
    resource_location = var.resource_location
    resource_group_name = var.resource_group_name[0]
    subnet_id = module.virtual_network.firewall_subnetid
    depends_on = [ module.virtual_network ]
    routetable_name = var.routetable_name
    spoke_subnetid = module.virtual_network.spoke_subnetid
    vm_private_ip = module.windows_vm.vm_private_ip
    spoke_subnet_cidr = module.virtual_network.spoke_subnet_ip[0]
}

module "windows_vm" {
    source = "./modules/windows_vm"
    resource_group_name = var.resource_group_name[1]
    resource_location = var.resource_location
    subnet_id = module.virtual_network.spoke_subnetid
    vm_name = var.vm_name
    vm_size = var.vm_size
    admin_username = var.admin_username
    admin_password = var.admin_password
}