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
