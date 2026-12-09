variable "name" {
  type = string
}

variable "alert_emails" {
  description = "Email recipients for every threshold. With an empty set, Azure emails the subscription Owners."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition = length(var.alert_emails) <= 5 && alltrue([
      for email in var.alert_emails : can(regex("^[^@[:space:]]+@[^@[:space:]]+\\.[^@[:space:]]+$", email))
    ])
    error_message = "Supply at most five valid email addresses."
  }
}

variable "subscription_id" {
  description = "UUID of the subscription whose spending is tracked."
  type        = string
  nullable    = false
}

variable "monthly_amount" {
  description = "Monthly budget in the subscription's billing currency."
  type        = number
  nullable    = false

  validation {
    condition     = var.monthly_amount > 0
    error_message = "The monthly budget must be greater than zero."
  }
}

variable "start_month" {
  description = "First calendar month to track, in YYYY-MM format. Keep this value stable after creation."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{4}-(0[1-9]|1[0-2])$", var.start_month))
    error_message = "Use a calendar month in YYYY-MM format."
  }
}
