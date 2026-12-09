variable "name" {
  description = "Fully qualified domain name of the private DNS zone."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group that will own the zone."
  type        = string
}

variable "tags" {
  description = "Azure resource tags supplied by the owning scope."
  type        = map(string)
  nullable    = false
}

variable "virtual_network_links" {
  description = "Links keyed by link name. Supply full VNet resource IDs, including for VNets in other subscriptions. Enable registration to register VM hostnames automatically."
  type = map(object({
    virtual_network_id   = string
    registration_enabled = optional(bool, false)
  }))
  default  = {}
  nullable = false
}

variable "a_records" {
  description = "IPv4 record sets keyed by name relative to the zone. Use @ for the zone apex. TTL is in seconds."
  type = map(object({
    addresses = set(string)
    ttl       = optional(number, 300)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for record in values(var.a_records) : length(record.addresses) > 0])
    error_message = "Each A record set needs at least one IPv4 address."
  }
}

variable "cname_records" {
  description = "Aliases keyed by name relative to the zone, each pointing to a fully qualified hostname. TTL is in seconds."
  type = map(object({
    target = string
    ttl    = optional(number, 300)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = !contains(keys(var.cname_records), "@")
    error_message = "A CNAME must use a name below the zone apex."
  }

  validation {
    condition = length(distinct([
      for name in concat(keys(var.a_records), keys(var.cname_records)) : lower(name)
    ])) == length(var.a_records) + length(var.cname_records)
    error_message = "Use unique record-set names across A and CNAME records, ignoring case."
  }
}
