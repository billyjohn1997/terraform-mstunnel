terraform {

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.116.0, < 5.0.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = ">= 2.0.0, < 3.0.0"
    }

  }

  backend "azurerm" {
    use_azuread_auth     = true
    tenant_id            = "35dc418f-1c0f-4a30-8815-f766006004a6"
    subscription_id      = "79821212-70c7-4213-858d-6b103d09f3e0"
    resource_group_name  = "rg-uks-dev-mgmt"
    storage_account_name = "sauksdevmgmt01"
    container_name       = "tfstatefiles"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  tenant_id           = var.config.tenant_id
  subscription_id     = var.config.subscription_id
  storage_use_azuread = true

}