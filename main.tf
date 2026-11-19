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

###=================================================================###
###==================== Storage Accounts ===========================###
###=================================================================###

resource "azurerm_storage_account" "fileshare" {
  name                            = "st${var.config.region_short}${var.config.env}fileshare01"
  resource_group_name             = azurerm_resource_group.resource_groups["storage"].name
  location                        = var.config.region
  account_replication_type        = "LRS"
  account_tier                    = "Standard"
  account_kind                    = "StorageV2"
  shared_access_key_enabled       = false
  public_network_access_enabled   = false
  default_to_oauth_authentication = true
}

resource "azapi_update_resource" "storage_smb_oauth" {
  type = "Microsoft.Storage/storageAccounts@2025-01-01"

  resource_id = azurerm_storage_account.fileshare.id

  body = {
    properties = {
      azureFilesIdentityBasedAuthentication = {
        smbOAuthSettings = {
          isSmbOAuthEnabled = true
        }
      }
    }
  }
}

resource "azurerm_storage_share" "vmshare" {

  for_each = var.fileshares

  name               = each.value.name
  storage_account_id = azurerm_storage_account.fileshare.id
  access_tier        = each.value.access_tier
  quota              = each.value.quota
}



