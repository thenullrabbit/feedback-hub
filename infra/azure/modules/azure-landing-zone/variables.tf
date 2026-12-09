variable "name" {
  description = "Management group ID, unique within the tenant."
  type        = string
}

variable "display_name" {
  type = string
}

variable "workload_subscription_ids" {
  description = "Workload subscription UUIDs keyed by stable application aliases."
  type        = map(string)
  nullable    = false
}

variable "connectivity_subscription_id" {
  description = "UUID of the shared networking subscription excluded from workload membership."
  type        = string
  nullable    = false
}
