variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment_name" {
  type = string
}

variable "app_name" {
  type = string
}

variable "image" {
  description = "Public container image to serve over HTTPS."
  type        = string
}

variable "target_port" {
  description = "HTTP port the container listens on."
  type        = number
}

variable "tags" {
  description = "Azure resource tags supplied by the owning scope."
  type        = map(string)
  nullable    = false
}
