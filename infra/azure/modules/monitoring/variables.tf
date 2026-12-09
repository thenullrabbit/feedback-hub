variable "name" {
  description = "Metric alert name, also used to name its email action group."
  type        = string
}

variable "resource_group_name" {
  type = string
}

variable "short_name" {
  description = "Action group display name (up to 12 characters)."
  type        = string
}

variable "target_resource_id" {
  description = "Full Azure resource ID of the single resource to monitor."
  type        = string
}

variable "metric" {
  description = "Platform metric, threshold in its native units, and evaluation timing."
  type = object({
    namespace   = string
    name        = string
    threshold   = number
    frequency   = string
    window_size = string
  })
}

variable "email_address" {
  description = "Email receiver for the metric alert."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$", var.email_address))
    error_message = "Supply a valid email address for the action group."
  }
}

variable "enabled" {
  description = "Enable metric evaluation and its email action group."
  type        = bool
  default     = false
  nullable    = false
}

variable "tags" {
  description = "Azure resource tags supplied by the owning scope."
  type        = map(string)
  nullable    = false
}
