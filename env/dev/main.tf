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
          private_ip_address_allocation = "Dynamic"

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


###=================================================================###
###==================== Load Balancer ===========================###
###=================================================================###

resource "azurerm_public_ip" "lb_pip" {
  name                = "pip-lb-${var.config.region_short}-${var.config.env}-${var.config.project_name}-001"
  location            = var.config.region
  resource_group_name = azurerm_resource_group.resource_groups["network"].name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = [1, 2, 3]

  domain_name_label = "platformmstunnel${var.config.env}"

}

resource "azurerm_lb" "load_balancer" {
  name                = "lb-${var.config.region_short}-${var.config.env}-${var.config.project_name}-001"
  location            = var.config.region
  resource_group_name = azurerm_resource_group.resource_groups["network"].name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "LoadBalancerFrontEnd"
    public_ip_address_id = azurerm_public_ip.lb_pip.id

  }
}

resource "azurerm_lb_backend_address_pool" "be_pool" {
  name            = "beap-${var.config.env}-mstunnel"
  loadbalancer_id = azurerm_lb.load_balancer.id

}

resource "azurerm_network_interface_backend_address_pool_association" "be_pool_assoc" {

  for_each = module.avm-res-compute-virtualmachine

  backend_address_pool_id = azurerm_lb_backend_address_pool.be_pool.id
  ip_configuration_name   = "ipconfig1"
  network_interface_id    = each.value.network_interfaces.nic1.id
}

resource "azurerm_lb_probe" "lb-probe" {
  name                = "mstunnel-health-probe"
  loadbalancer_id     = azurerm_lb.load_balancer.id
  protocol            = "Tcp"
  port                = 443
  interval_in_seconds = 5
  number_of_probes    = 3
}

resource "azurerm_lb_rule" "lb-rule-tcp-443" {
  name                           = "lb-rule-inbound-tcp-443"
  loadbalancer_id                = azurerm_lb.load_balancer.id
  protocol                       = "Tcp"
  frontend_port                  = 443
  backend_port                   = 443
  tcp_reset_enabled              = true
  frontend_ip_configuration_name = azurerm_lb.load_balancer.frontend_ip_configuration[0].name
  load_distribution              = "SourceIP"

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.be_pool.id
  ]

  probe_id = azurerm_lb_probe.lb-probe.id

}

resource "azurerm_lb_rule" "lb-rule-udp-443" {
  name                           = "lb-rule-inbound-udp-443"
  loadbalancer_id                = azurerm_lb.load_balancer.id
  protocol                       = "Udp"
  frontend_port                  = 443
  backend_port                   = 443
  frontend_ip_configuration_name = azurerm_lb.load_balancer.frontend_ip_configuration[0].name
  load_distribution              = "SourceIP"

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.be_pool.id
  ]

  probe_id = azurerm_lb_probe.lb-probe.id

}