policytest {
  targets = ["cosmosdb_account.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "azurerm_cosmosdb_account" "module_defaults" {
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

# Public, but only for the addresses it lists.
resource "azurerm_cosmosdb_account" "listed_addresses" {
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = ["203.0.113.0/24"]
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

# Public, but only for the subnets it lists.
resource "azurerm_cosmosdb_account" "listed_subnets" {
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = true
    virtual_network_rule               = [{ id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-example/providers/Microsoft.Network/virtualNetworks/vnet-example/subnets/snet-example" }]
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "account_keys_on" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = true
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "key_metadata_writes_on" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = true
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "open_to_every_address" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "ip_ranges_left_out" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = null
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

# One range that covers every address undoes the others.
resource "azurerm_cosmosdb_account" "ip_ranges_cover_everybody" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = ["203.0.113.0/24", "0.0.0.0/0"]
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

# 0.0.0.0 stands for every Azure datacentre, so other customers get in as well.
resource "azurerm_cosmosdb_account" "all_of_azure_listed" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = ["203.0.113.0/24", "0.0.0.0"]
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

# Rules do nothing while the filter is off.
resource "azurerm_cosmosdb_account" "subnets_with_the_filter_off" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = [{ id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-example/providers/Microsoft.Network/virtualNetworks/vnet-example/subnets/snet-example" }]
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "subnet_filter_with_no_rules" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = true
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = true
    virtual_network_rule               = []
    backup                             = [{ type = "Continuous" }]
    capabilities                       = []
  }
}

resource "azurerm_cosmosdb_account" "periodic_backup" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Periodic" }]
    capabilities                       = []
  }
}

# An API for Cassandra account cannot have continuous backup, so it is left alone.
resource "azurerm_cosmosdb_account" "cassandra_with_periodic_backup" {
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = [{ type = "Periodic" }]
    capabilities                       = [{ name = "EnableCassandra" }]
  }
}

# Azure takes periodic backups when there is no backup block.
resource "azurerm_cosmosdb_account" "no_backup_block" {
  expect_failure = true
  attrs = {
    local_authentication_enabled       = false
    access_key_metadata_writes_enabled = false
    public_network_access_enabled      = false
    ip_range_filter                    = []
    is_virtual_network_filter_enabled  = false
    virtual_network_rule               = []
    backup                             = []
    capabilities                       = []
  }
}
