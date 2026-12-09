variable "helpdesk_subscription_id" {
  description = "Helpdesk Dev subscription UUID from the architect bootstrap."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("(?i)^[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}$", var.helpdesk_subscription_id))
    error_message = "Supply the Helpdesk Dev subscription UUID."
  }
}

variable "monthly_budget" {
  description = "Monthly amount to track in the Helpdesk subscription's billing currency."
  type        = number
  default     = 10
  nullable    = false
}

variable "budget_start_month" {
  description = "First month for a dedicated Helpdesk subscription budget (YYYY-MM). Omit to defer this budget."
  type        = string
  default     = null
}

variable "budget_alert_emails" {
  description = "Email recipients for a dedicated Helpdesk budget. Defaults to the subscription Owners."
  type        = set(string)
  default     = []
}

variable "enable_smoke_test" {
  description = "Deploy the HTTP Container Apps trial after reviewing its costs."
  type        = bool
  default     = false
  nullable    = false
}
