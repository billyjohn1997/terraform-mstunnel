config = {
  subscription_id = "79821212-70c7-4213-858d-6b103d09f3e0"
  tenant_id       = "35dc418f-1c0f-4a30-8815-f766006004a6"
  env             = "dev"
  region          = "uksouth"
  region_short    = "uks"
  project_name    = "mstunnel"
}

network = {
  address_space = ["10.0.1.0/24"]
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
  vm1 = {
    vm_number      = "001"
    admin_username = "vmadmin1"
    size           = "Standard_D2als_v6"
    zone           = "1"
    os_type        = "Linux"

    source_image_reference = {
      offer     = "RHEL"
      publisher = "RedHat"
      sku       = "9-lvm-gen2"
      version   = "latest"
    }

    patch_window = {
      start_date_time = "2026-11-30 12:00"
      recur_every     = "2Weeks Monday"
    }
  }

  vm2 = {
    vm_number      = "002"
    admin_username = "vmadmin1"
    size           = "Standard_D2als_v6"
    zone           = "2"
    os_type        = "Linux"

    source_image_reference = {
      offer     = "RHEL"
      publisher = "RedHat"
      sku       = "9-lvm-gen2"
      version   = "latest"
    }

    patch_window = {
      start_date_time = "2026-11-30 12:00"
      recur_every     = "2Weeks Wednesday"
    }    
  }

  # vm3 = {
  #   vm_number      = "003"
  #   admin_username = "vmadmin1"
  #   size           = "Standard_D2als_v6"
  #   zone           = "3"
  #   os_type        = "Linux"

  #   source_image_reference = {
  #     offer     = "RHEL"
  #     publisher = "RedHat"
  #     sku       = "9-lvm-gen2"
  #     version   = "latest"
  #   }

  #   patch_window = {
  #     start_date_time = "2026-11-30 12:00"
  #     recur_every     = "2Weeks Friday"
  #   }    
  # }
}

subnets = {

  vm = {
    address_prefixes                = ["10.0.1.0/27"]
    default_outbound_access_enabled = false
  }

  storage = {
    address_prefixes                = ["10.0.1.32/27"]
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