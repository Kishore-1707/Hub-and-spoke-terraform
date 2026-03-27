#This resource block is for creating two resource groups
resource "azurerm_resource_group" "rg-block" {
  for_each = toset(var.resource_group_name)
  name = each.key
  location = var.resource_location
}