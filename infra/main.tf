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

resource "azurerm_storage_data_lake_gen2_filesystem" "bronze_fs"{
    name                    = "bronze"
    storage_account_id   = azurerm_storage_account.st_f.id
}

resource "azurerm_storage_container" "silver"{
    name                    = "silver"
    storage_account_id   = azurerm_storage_account.st_f.id
    container_access_type   = "private"
}

resource "azurerm_storage_container" "gold"{
    name                    = "gold"
    storage_account_id    = azurerm_storage_account.st_f.id
    container_access_type   = "private"
}

resource "azurerm_storage_data_lake_gen2_path" "bronze_raw" {
  path               = "raw"
  filesystem_name    = azurerm_storage_data_lake_gen2_filesystem.bronze_fs.name
  storage_account_id = azurerm_storage_account.st_f.id
  resource           = "directory"
}

resource "azurerm_storage_data_lake_gen2_path" "silver_cleaned" {
  path               = "cleaned"
  filesystem_name    = azurerm_storage_container.silver.name
  storage_account_id = azurerm_storage_account.st_f.id
  resource           = "directory"
}

resource "azurerm_storage_data_lake_gen2_path" "gold_processed" {
  path               = "processed"
  filesystem_name    = azurerm_storage_container.gold.name
  storage_account_id = azurerm_storage_account.st_f.id
  resource           = "directory"
}

resource "azurerm_synapse_workspace" "syn_ws" {
    name                = "synapsefrauddev"
    resource_group_name = azurerm_resource_group.rg_f.name
    location            = azurerm_resource_group.rg_f.location

    storage_data_lake_gen2_filesystem_id = azurerm_storage_data_lake_gen2_filesystem.bronze_fs.id

    managed_resource_group_name    = "rg-fraud-detection-dev-managed"

    sql_administrator_login          = "sqladminuser"
    sql_administrator_login_password = "Sanjeevsql@4"

    managed_virtual_network_enabled  = true
    public_network_access_enabled    = true

    identity{
        type = "SystemAssigned"
    }
}

resource "azurerm_synapse_spark_pool" "spark_f" {
  name                 = "spfrauddev"
  synapse_workspace_id = azurerm_synapse_workspace.syn_ws.id

  node_size_family     = "MemoryOptimized"
  node_size            = "Small"

  node_count           = 3        # number of worker nodes

  spark_version        = "3.4"  
}