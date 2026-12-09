variable "location" {
  type    = string
  default = "eastus"
}

variable "developer_object_id" {
  description = "Tenant object ID for the Application Developer."
  type        = string
  nullable    = false
}

variable "devops_upn" {
  description = "DevOps Engineer username in a verified tenant domain."
  type        = string
  nullable    = false
}
