variable "azure_subscription_id" {
  type        = string
  description = "Subscription whose foundation state the CI role can access."
}

variable "architect_object_id" {
  type        = string
  description = "Entra object ID of the Architect who owns the FeedbackHub application."
}

variable "existing_github_oidc_provider_arn" {
  type        = string
  default     = null
  description = "Existing account-wide GitHub OIDC provider, if already configured."
}

variable "developer_email" {
  description = "External email for the Application Developer."
  type        = string
  nullable    = false
}

variable "devops_upn" {
  description = "DevOps Engineer username in a verified tenant domain."
  type        = string
  nullable    = false
}


variable "devops_initial_password" {
  type      = string
  sensitive = true
}

variable "location" {
  type    = string
  default = "eastus"
}
