variable "feedbackhub_subscription_id" {
  description = "Feedback Hub Dev subscription UUID from the architect bootstrap."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("(?i)^[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}$", var.feedbackhub_subscription_id))
    error_message = "Supply the Feedback Hub Dev subscription UUID."
  }
}

variable "monthly_budget" {
  description = "Monthly amount to track in the Feedback Hub subscription's billing currency."
  type        = number
  default     = 10
  nullable    = false
}

variable "budget_start_month" {
  description = "First month for a dedicated Feedback Hub subscription budget (YYYY-MM). Omit to defer this budget."
  type        = string
  default     = null
}

variable "budget_alert_emails" {
  description = "Email recipients for a dedicated Feedback Hub budget. Defaults to the subscription Owners."
  type        = set(string)
  default     = []
}

variable "enable_acr" {
  description = "Create the billable Feedback Hub Basic registry."
  type        = bool
  default     = false
  nullable    = false
}

variable "acr_storage_alert" {
  description = "Omit to skip monitoring resources. Supply an email to provision a disabled storage alert and action group. Set enabled to true to activate both."
  type = object({
    email_address = string
    enabled       = optional(bool, false)
  })
  default = null
  validation {
    condition     = var.acr_storage_alert == null || var.enable_acr
    error_message = "Enable the Feedback Hub registry before configuring its storage alert."
  }
}
