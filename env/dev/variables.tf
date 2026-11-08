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
