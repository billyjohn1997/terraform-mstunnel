resource "azurerm_resource_group" "compute" {
  name = "rg-${var.config.region_short}-${var.config.env}-compute"
  location = var.config.region
}