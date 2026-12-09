variable "name" { type = string }

variable "group" { type = string }

variable "location" { type = string }

variable "cidr" { type = string }

variable "subnets" {
  type    = map(string)
  default = {}
}
