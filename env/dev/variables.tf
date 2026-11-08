variable "config" {
  type = object({
    subscription_id = string
    tenant_id       = string
  })
}
