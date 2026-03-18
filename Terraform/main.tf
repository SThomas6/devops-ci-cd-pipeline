terraform {
  required_version = ">= 1.12"
  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = ">= 2.8.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.55.0"
    }
  }
}

provider "azapi" {
  subscription_id = local.subscription_id
}

provider "azurerm" {
  features {}
  subscription_id = local.subscription_id
}