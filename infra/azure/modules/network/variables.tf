variable "name" { type = string }

variable "group" { type = string }


variable "cidr" { type = string }

variable "subnets" {
  type    = map(string)
  default = {}
}

variable "tags" {
  description = "Azure resource tags supplied by the owning scope."
  type        = map(string)
  nullable    = false
}
