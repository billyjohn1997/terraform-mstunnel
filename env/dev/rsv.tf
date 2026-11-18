resource "azurerm_recovery_services_vault" "rsv" {
  name                = "rsv-${var.config.region_short}-${var.config.env}-${var.config.project_name}"
  location            = var.config.region
  resource_group_name = azurerm_resource_group.resource_groups["storage"].name

  sku                           = "Standard"
  storage_mode_type             = "LocallyRedundant"
  public_network_access_enabled = false
}

resource "azurerm_backup_policy_vm" "vm_backup_policy" {
  name                = "mstunnel-${var.config.region_short}-${var.config.env}-backup-policy"
  resource_group_name = azurerm_recovery_services_vault.rsv.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name

  policy_type                    = "V2"
  timezone                       = "GMT Standard Time"
  instant_restore_retention_days = "5"
  consistency_type               = "OnlyCrashConsistent"

  instant_restore_resource_group {
    prefix = "rg-${var.config.region_short}-${var.config.env}-vm-snapshots"
  }

  backup {
    frequency = "Weekly"
    time      = "06:00"
    weekdays  = ["Monday"]
  }

  retention_weekly {
    count    = 4
    weekdays = ["Monday"]
  }

  retention_monthly {
    count    = 2
    weeks    = ["First"]
    weekdays = ["Monday"]
  }
}

resource "azurerm_backup_protected_vm" "vm_backup" {
  for_each = module.avm-res-compute-virtualmachine

  resource_group_name = azurerm_recovery_services_vault.rsv.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.rsv.name

  source_vm_id     = each.value.virtual_machine_azurerm.id
  backup_policy_id = azurerm_backup_policy_vm.vm_backup_policy.id
}