output "vm_private_ip" {
  value       = azurerm_network_interface.nic.private_ip_address
  description = "Private IP address of the Windows VM"
}
