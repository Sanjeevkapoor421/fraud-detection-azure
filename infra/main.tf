terraform {
    required_providers{
        azurerm= {
            source = "hashicorp/azurerm"
            version = "~> 4.0"
        }
    }
    required_version = ">= 1.6.0"
}

provider "azurerm" {
    features{}
    subscription_id = "fa3358fb-d26e-4678-b3c8-439c08c62270"
}

resource "azurerm_resource_group" "rg_f" {
    name = "rg-fraud-detection-dev"
    location = "germanywestcentral"
}

resource "azurerm_storage_account" "st_f"{
    name                     = "stfrauddetection"
    resource_group_name      = azurerm_resource_group.rg_f.name
    location                 = azurerm_resource_group.rg_f.location
    account_tier             = "Standard"
    account_replication_type = "LRS"
    account_kind             = "StorageV2"

    is_hns_enabled           = true
}