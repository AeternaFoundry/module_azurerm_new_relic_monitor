variable "new_relic_monitors" {
  description = <<EOT
Map of new_relic_monitors, attributes below
Required:
    - location
    - name
    - resource_group_name
    - plan (block):
        - billing_cycle (optional)
        - effective_date (required)
        - plan_id (optional)
        - usage_type (optional)
    - user (block):
        - email (required)
        - first_name (required)
        - last_name (required)
        - phone_number (required)
Optional:
    - account_creation_source
    - account_id
    - ingestion_key
    - ingestion_key_key_vault_id (with ingestion_key_key_vault_secret_name, reads ingestion_key from Key Vault instead)
    - ingestion_key_key_vault_secret_name (with ingestion_key_key_vault_id, reads ingestion_key from Key Vault instead)
    - org_creation_source
    - organization_id
    - user_id
    - identity (block):
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    location                            = string
    name                                = string
    resource_group_name                 = string
    account_creation_source             = optional(string)
    account_id                          = optional(string)
    ingestion_key                       = optional(string)
    ingestion_key_key_vault_id          = optional(string)
    ingestion_key_key_vault_secret_name = optional(string)
    org_creation_source                 = optional(string)
    organization_id                     = optional(string)
    user_id                             = optional(string)
    plan = object({
      billing_cycle  = optional(string)
      effective_date = string
      plan_id        = optional(string)
      usage_type     = optional(string)
    })
    user = object({
      email        = string
      first_name   = string
      last_name    = string
      phone_number = string
    })
    identity = optional(object({
      type = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        (v.ingestion_key_key_vault_id == null) == (v.ingestion_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both ingestion_key_key_vault_id and ingestion_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        can(regex("^[\\w\\-]{1,32}$", v.name))
      )
    ])
    error_message = "name must be between 1 and 32 characters in length and may contain only letters, numbers, hyphens and underscores"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.plan.billing_cycle == null || (contains(["MONTHLY", "WEEKLY", "YEARLY"], v.plan.billing_cycle))
      )
    ])
    error_message = "must be one of: \"MONTHLY\", \"WEEKLY\", \"YEARLY\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.plan.plan_id == null || (contains(["newrelic-pay-as-you-go-free-live"], v.plan.plan_id))
      )
    ])
    error_message = "must be one of: \"newrelic-pay-as-you-go-free-live\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.plan.usage_type == null || (contains(["COMMITTED", "PAYG"], v.plan.usage_type))
      )
    ])
    error_message = "must be one of: \"COMMITTED\", \"PAYG\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.user.email) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.user.first_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.user.last_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        length(v.user.phone_number) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.account_creation_source == null || (contains(["LIFTR", "NEWRELIC"], v.account_creation_source))
      )
    ])
    error_message = "must be one of: \"LIFTR\", \"NEWRELIC\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.account_id == null || (length(v.account_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.identity == null || (contains(["SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.ingestion_key == null || (length(v.ingestion_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.organization_id == null || (length(v.organization_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.org_creation_source == null || (contains(["LIFTR", "NEWRELIC"], v.org_creation_source))
      )
    ])
    error_message = "must be one of: \"LIFTR\", \"NEWRELIC\""
  }
  validation {
    condition = alltrue([
      for k, v in var.new_relic_monitors : (
        v.user_id == null || (length(v.user_id) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

