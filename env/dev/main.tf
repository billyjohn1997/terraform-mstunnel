###=================================================================###
###==================== Resource Groups ============================###
###=================================================================###

resource "azurerm_resource_group" "compute" {
  name = "rg-${var.config.region_short}-${var.config.env}-compute"
  location = var.config.region
}

resource "azurerm_resource_group" "storage" {
  name = "rg-${var.config.region_short}-${var.config.env}-storage"
  location = var.config.region
}

resource "azurerm_resource_group" "network" {
  name = "rg-${var.config.region_short}-${var.config.env}-network"
  location = var.config.region
}

###=================================================================###
###==================== Virtual Networks ===========================###
###=================================================================###

resource "azurerm_virtual_network" "spoke" {
  name = "vnet-${var.config.region_short}-${var.config.env}-${var.config.project_name}-spoke-01"
  resource_group_name = azurerm_resource_group.network.name
  location = azurerm_resource_group.network.location
  address_space = var.network.address_space
  dns_servers = [ "10.0.0.10", "10.0.0.11" ]
}

resource "azurerm_subnet" "pesubnet" {
  name = "sub-${var.config.region_short}-${var.config.env}-${var.config.project_name}-pe"
  resource_group_name = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.spoke.name  
  address_prefixes = [cidrsubnet(var.network.address_space[0], 3, 0)]
  default_outbound_access_enabled = false
}

###=================================================================###
###==================== Storage Accounts ===========================###
###=================================================================###

resource "azurerm_storage_account" "fileshare" {
  name = "st${var.config.region_short}${var.config.env}fileshare01"
  resource_group_name = azurerm_resource_group.storage.name
  location = azurerm_resource_group.storage.location
  account_replication_type = "LRS"
  account_tier = "Standard"
  account_kind = "StorageV2"
}

resource "azurerm_storage_share" "vmshare" {
  name = "mstunnelresources"
  storage_account_id = azurerm_storage_account.fileshare.id
  access_tier = "Cool"
  quota = 10
}

###=================================================================###
###==================== Virtual Machines ===========================###
###=================================================================###

resource "azurerm_linux_virtual_machine" "vm1" {
  name                = "vm-${var.config.region_short}-${var.config.env}-${var.config.project_name}-01"
  resource_group_name = azurerm_resource_group.compute.name
  location            = azurerm_resource_group.compute.location
  size                = "Standard_D2als_v7"
  admin_username      = "adminuser"
  admin_password = data.azurerm_key_vault_secret.vm1.value
  disable_password_authentication = false
  network_interface_ids = [
    azurerm_network_interface.vmnic1.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "RedHat"
    offer     = "RHEL"
    sku       = "9-lvm-gen2"
    version   = "latest"
  }
}

resource "azurerm_network_interface" "vmnic1" {
  name                = "nic-vm-${var.config.region_short}-${var.config.env}-${var.config.project_name}-01"
  location            = azurerm_resource_group.compute.location
  resource_group_name = azurerm_resource_group.compute.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.pesubnet.id
    private_ip_address_allocation = "Dynamic"
  }
}