variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }

variable "firewall_subnet_id" {
  type        = string
  description = "ID of AzureFirewallSubnet in the connectivity hub."
}

variable "management_subnet_id" {
  type        = string
  description = "ID of AzureFirewallManagementSubnet in the connectivity hub."
}
