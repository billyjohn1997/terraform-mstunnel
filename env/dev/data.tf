# data "azurerm_key_vault" "kv" {
#   name = "kv-${var.config.region_short}-${var.config.env}-01"
#   resource_group_name = "rg-${var.config.region_short}-${var.config.env}-mgmt"
# }

# data "azurerm_key_vault_secret" "vm1" {
#   name = "vm"
#   key_vault_id = data.azurerm_key_vault.kv.id
# }

# data "azurerm_key_vault_secret" "vm2" {
#   name = "vm2"
#   key_vault_id = data.azurerm_key_vault.kv.id
# }