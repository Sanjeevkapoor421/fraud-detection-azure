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