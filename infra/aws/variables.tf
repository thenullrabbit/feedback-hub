variable "resource_group_name" {
  type        = string
  description = "Azure resource group for the remote state key."

  validation {
    condition     = trimspace(var.resource_group_name) != ""
    error_message = "Set the resource group assigned by Azure."
  }
}
