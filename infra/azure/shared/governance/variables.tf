variable "azure_subscription_id" {
  type        = string
  description = "Existing connectivity subscription where the architect manages foundation resources."
}

variable "architect_object_id" {
  type        = string
  description = "Entra object ID of the Architect who owns the FeedbackHub application."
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
