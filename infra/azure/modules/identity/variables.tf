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


variable "resource_group_id" {
  description = "Resource group where the team receives access."
  type        = string
}

variable "devops_initial_password" {
  type      = string
  sensitive = true
}
