###=================================================================###
###==================== Resource Groups ============================###
###=================================================================###

resource "azurerm_resource_group" "resource_groups" {
  for_each = var.resource_groups
  name     = "rg-${var.config.region_short}-${var.config.env}-${each.key}-${each.value.number}"
  location = var.config.region
}

###=================================================================###
###==================== Virtual Networks ===========================###
###=================================================================###

resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.config.region_short}-${var.config.env}-${var.config.project_name}-spoke-01"
  resource_group_name = azurerm_resource_group.resource_groups["network"].name
  location            = var.config.region
  address_space       = var.network.address_space
  dns_servers         = ["10.0.0.10", "10.0.0.11"]
}

resource "azurerm_subnet" "subnets" {
  for_each = var.subnets

  name                            = "snet-${var.config.region_short}-${var.config.env}-${var.config.project_name}-${each.key}"
  resource_group_name             = azurerm_resource_group.resource_groups["network"].name
  virtual_network_name            = azurerm_virtual_network.spoke.name
  address_prefixes                = each.value.address_prefixes
  default_outbound_access_enabled = each.value.default_outbound_access_enabled

}