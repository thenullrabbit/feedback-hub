variable "github_oidc_subject" {
  description = "Exact GitHub OIDC subject for the workflow allowed to access the Azure foundation state."
  type        = string
  nullable    = false
}

variable "state_key" {
  description = "S3 object key for the Terraform state accessible to network CI."
  type        = string
}

variable "existing_github_oidc_provider_arn" {
  type        = string
  default     = null
  description = "Existing account-wide GitHub OIDC provider, if already configured."
}
