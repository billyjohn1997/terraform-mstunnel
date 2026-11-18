resource "azurerm_maintenance_configuration" "linux_patching" {

  for_each = var.virtual_machines

  name                = "mc-vm-${var.config.region_short}-${var.config.env}-mst-${each.value.vm_number}"
  resource_group_name = azurerm_resource_group.resource_groups["compute"].name
  location            = var.config.region

  scope                    = "InGuestPatch"
  in_guest_user_patch_mode = "User"



  window {
    start_date_time = each.value.patch_window.start_date_time
    duration        = "02:00"
    time_zone       = "GMT Standard Time"
    recur_every     = each.value.patch_window.recur_every
  }

  install_patches {
    reboot = "IfRequired"

    linux {
      classifications_to_include = [
        "Critical",
        "Security"
      ]
    }
  }

}

resource "azurerm_maintenance_assignment_virtual_machine" "linux_patching" {
  for_each = module.avm-res-compute-virtualmachine
  location = var.config.region

  maintenance_configuration_id = azurerm_maintenance_configuration.linux_patching[each.key].id

  virtual_machine_id = each.value.virtual_machine_azurerm.id

}
