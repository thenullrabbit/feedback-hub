variable "state_key" {
  description = "S3 object key for the Terraform state accessible to network CI."
  type        = string
}

variable "existing_github_oidc_provider_arn" {
  type        = string
  default     = null
  description = "Existing account-wide GitHub OIDC provider, if already configured."
}
