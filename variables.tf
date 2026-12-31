variable "cosmosdb_mongo_collections" {
  description = <<EOT
Map of cosmosdb_mongo_collections, attributes below
Required:
    - account_name
    - database_name
    - name
    - resource_group_name
Optional:
    - analytical_storage_ttl
    - default_ttl_seconds
    - shard_key
    - throughput
    - autoscale_settings (block):
        - max_throughput (optional)
    - index (block):
        - keys (required)
        - unique (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    account_name           = string
    database_name          = string
    name                   = string
    resource_group_name    = string
    analytical_storage_ttl = optional(number)
    default_ttl_seconds    = optional(number)
    shard_key              = optional(string)
    throughput             = optional(number)
    autoscale_settings = optional(object({
      max_throughput = optional(number)
    }))
    index = optional(list(object({
      keys   = list(string)
      unique = optional(bool)
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        length(v.name) >= 1 && length(v.name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        can(regex("^[-a-z0-9]{3,50}$", v.account_name))
      )
    ])
    error_message = "must be 3 - 50 characters long, and contain only letters, numbers and hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        length(v.database_name) >= 1 && length(v.database_name) <= 255
      )
    ])
    error_message = "must be between 1 and 255 characters"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        v.shard_key == null || (length(v.shard_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        v.default_ttl_seconds == null || ((v.default_ttl_seconds >= -1))
      )
    ])
    error_message = "all of: must be at least -1 (1 further check(s) enforced by the provider, not mirrored here)"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        v.analytical_storage_ttl == null || (v.analytical_storage_ttl >= -1)
      )
    ])
    error_message = "must be at least -1"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        v.throughput == null || ((v.throughput >= 400) && ((v.throughput % 100) == 0))
      )
    ])
    error_message = "all of: must be at least 400; must be divisible by 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.cosmosdb_mongo_collections : (
        v.autoscale_settings == null || (v.autoscale_settings.max_throughput == null || ((v.autoscale_settings.max_throughput >= 1000) && ((v.autoscale_settings.max_throughput % 1000) == 0)))
      )
    ])
    error_message = "all of: must be at least 1000; must be divisible by 1000"
  }
}

