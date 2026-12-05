config = {
  subscription_id = "74ddc624-1077-4d06-8b61-517502560d81"
  tenant_id       = "35dc418f-1c0f-4a30-8815-f766006004a6"
  env             = "prod"
  region          = "uksouth"
  region_short    = "uks"
  project_name    = "mstunnel"
}

network = {
  address_space = ["10.0.2.0/24"]
}

resource_groups = {
  network = {
    number = "001"
  }
  compute = {
    number = "001"
  }
  storage = {
    number = "001"
  }
}

virtual_machines = {
  # vm1 = {
  #   vm_number      = "001"
  #   admin_username = "vmadmin1"
  #   size           = "Standard_D2als_v6"
  #   zone           = "1"
  #   os_type        = "Linux"
  #   private_ip_address = "10.0.2.10"

  #   source_image_reference = {
  #     offer     = "RHEL"
  #     publisher = "RedHat"
  #     sku       = "9-lvm-gen2"
  #     version   = "latest"
  #   }

  #   patch_window = {
  #     start_date_time = "2026-12-23 23:00"
  #     recur_every     = "2Weeks Monday"
  #   }
  # }

  vm2 = {
    vm_number          = "002"
    admin_username     = "vmadmin1"
    size               = "Standard_D2als_v6"
    zone               = "2"
    os_type            = "Linux"
    private_ip_address = "10.0.2.11"

    source_image_reference = {
      offer     = "RHEL"
      publisher = "RedHat"
      sku       = "9-lvm-gen2"
      version   = "latest"
    }

    patch_window = {
      start_date_time = "2026-12-23 23:00"
      recur_every     = "2Weeks Wednesday"
    }
  }

  vm3 = {
    vm_number          = "003"
    admin_username     = "vmadmin1"
    size               = "Standard_D2als_v6"
    zone               = "3"
    os_type            = "Linux"
    private_ip_address = "10.0.2.12"

    source_image_reference = {
      offer     = "RHEL"
      publisher = "RedHat"
      sku       = "9-lvm-gen2"
      version   = "latest"
    }

    patch_window = {
      start_date_time = "2026-12-23 23:00"
      recur_every     = "2Weeks Friday"
    }
  }

}

subnets = {

  vm = {
    address_prefixes                = ["10.0.2.0/27"]
    default_outbound_access_enabled = false
  }

  storage = {
    address_prefixes                = ["10.0.2.32/27"]
    default_outbound_access_enabled = false
  }

}

fileshares = {

  mt-share = {
    name        = "mt-share"
    access_tier = "Cool"
    quota       = 10
  }

}