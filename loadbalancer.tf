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