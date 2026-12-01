variable "config" {
  type = object({
    subscription_id = string
    tenant_id       = string
    env             = string
    region          = string
    region_short    = string
    project_name    = string
  })
}

variable "network" {
  type = object({
    address_space = list(string)
  })
}

variable "resource_groups" {
  type = map(object({
    number = string
  }))
}

variable "virtual_machines" {
  type = map(object({
    vm_number          = string
    admin_username     = string
    size               = string
    zone               = string
    os_type            = string
    private_ip_address = string

    source_image_reference = object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    })

    patch_window = object({
      start_date_time = string
      recur_every     = string
    })

  }))

}

variable "subnets" {
  type = map(object({
    address_prefixes                = list(string)
    default_outbound_access_enabled = bool
  }))
}


variable "fileshares" {
  type = map(object({
    name        = string
    access_tier = string
    quota       = number
  }))
}