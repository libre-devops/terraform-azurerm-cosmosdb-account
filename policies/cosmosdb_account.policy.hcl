# Who can reach the data in a Cosmos DB account, and how it is backed up. In an HCP Terraform or Terraform Enterprise
# policy set these policies check every azurerm_cosmosdb_account in a plan, whichever module or resource block it
# comes from.
policy {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

resource_policy "azurerm_cosmosdb_account" "account_keys_off" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.local_authentication_enabled == false
    error_message = "Set local_authentication_enabled to false, so that an account key does not open the data and only Microsoft Entra ID does. Ignore this if the clients of the account cannot sign in with Entra ID."
  }
}

resource_policy "azurerm_cosmosdb_account" "key_metadata_writes_off" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.access_key_metadata_writes_enabled == false
    error_message = "Set access_key_metadata_writes_enabled to false, so that an account key cannot create or change databases, containers or throughput, and those changes need an Azure role. Ignore this if local_authentication_enabled is false, because then no key works, or if an application creates its own containers with the key."
  }
}

resource_policy "azurerm_cosmosdb_account" "public_access_narrowed" {
  enforcement_level = "advisory"

  locals {
    has_ip_ranges = attrs.ip_range_filter != null ? core::length(attrs.ip_range_filter) > 0 : false
    # A range that ends in /0 is every address, and 0.0.0.0 is all of Azure, other customers included.
    has_open_range = attrs.ip_range_filter != null ? core::anytrue([
      for range in attrs.ip_range_filter : core::endswith(range, "/0") || range == "0.0.0.0"
    ]) : false
    # Azure applies the subnet rules only while the filter is on.
    has_subnets = attrs.is_virtual_network_filter_enabled == true ? core::length(attrs.virtual_network_rule) > 0 : false
  }

  enforce {
    condition = core::anytrue([
      attrs.public_network_access_enabled == false,
      core::alltrue([core::anytrue([local.has_ip_ranges, local.has_subnets]), !local.has_open_range]),
    ])
    error_message = "Set public_network_access_enabled to false, so that the account does not answer every address on the internet. If it has to stay public, list addresses in ip_range_filter, or give virtual_network_rule blocks with is_virtual_network_filter_enabled set to true. Leave out ranges that end in /0, and 0.0.0.0, which lets in all of Azure, other customers included. Ignore this if callers in Azure have no fixed address."
  }
}

resource_policy "azurerm_cosmosdb_account" "continuous_backup_on" {
  enforcement_level = "advisory"

  # An API for Cassandra account has periodic backup only. Left out, capabilities is not known yet in the
  # plan for a new account. As text it is "(unknown)", so a backup block is judged before the account is made.
  filter = !core::contains_substring(core::valuetostring(attrs.capabilities), "EnableCassandra")

  enforce {
    # With no backup block, Azure decides the type and a plan may not know it, so it is judged after the apply.
    condition     = core::anytrue([for backup in attrs.backup : backup.type == "Continuous"])
    error_message = "Set type to Continuous in backup, so that you can restore the data yourself to any moment in the backup window. An account cannot go back to Periodic without being replaced."
  }
}
