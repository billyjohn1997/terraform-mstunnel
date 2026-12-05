###=================================================================###
###==================== Virtual Machines ===========================###
###=================================================================###

module "avm-res-compute-virtualmachine" {
  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.21.0"

  for_each = var.virtual_machines

  name                                                   = "vm-${var.config.region_short}-${var.config.env}-mst-${each.value.vm_number}"
  resource_group_name                                    = azurerm_resource_group.resource_groups["compute"].name
  location                                               = var.config.region
  zone                                                   = each.value.zone
  sku_size                                               = each.value.size
  admin_username                                         = each.value.admin_username
  disable_password_authentication                        = false
  os_type                                                = each.value.os_type
  source_image_reference                                 = each.value.source_image_reference
  encryption_at_host_enabled                             = false
  patch_mode                                             = "AutomaticByPlatform"
  bypass_platform_safety_checks_on_user_schedule_enabled = true
  patch_assessment_mode                                  = "AutomaticByPlatform"

  managed_identities = {
    system_assigned = true
  }

  network_interfaces = {
    nic1 = {
      name                  = "vm-${var.config.region_short}-${var.config.env}-mst-${each.value.vm_number}-nic"
      ip_forwarding_enabled = true


      ip_configurations = {
        ipconfig1 = {
          name                          = "ipconfig1"
          private_ip_subnet_resource_id = azurerm_subnet.subnets["vm"].id
          private_ip_address_allocation = "Static"
          private_ip_address            = each.value.private_ip_address

        }
      }
    }

  }

  os_disk = {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 64

  }

}

resource "azurerm_role_assignment" "rbac_share" {

  for_each = module.avm-res-compute-virtualmachine

  scope                = azurerm_storage_account.fileshare.id
  role_definition_name = "Storage File Data SMB MI Admin"
  principal_id         = each.value.system_assigned_mi_principal_id
  principal_type       = "ServicePrincipal"

}

resource "azurerm_private_endpoint" "fileshare_pe" {
  name                = "pe-file-${azurerm_storage_account.fileshare.name}"
  location            = var.config.region
  resource_group_name = azurerm_resource_group.resource_groups["storage"].name
  subnet_id           = azurerm_subnet.subnets["storage"].id

  private_service_connection {
    name                           = "psc-pe-file-${azurerm_storage_account.fileshare.name}"
    subresource_names              = ["file"]
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.fileshare.id
  }
}
