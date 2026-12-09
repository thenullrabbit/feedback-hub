variable "resource_group_name" {
  type        = string
  description = "Existing resource group for the network and VM."
}

variable "ssh_public_key_path" {
  type        = string
  description = "Path to the local public SSH key."
}

variable "ssh_source_cidr" {
  type        = string
  description = "Single public IPv4 address allowed to connect over SSH."

  validation {
    condition = (
      can(cidrnetmask(var.ssh_source_cidr)) &&
      endswith(var.ssh_source_cidr, "/32")
    )
    error_message = "Use your public IPv4 address followed by /32."
  }
}
