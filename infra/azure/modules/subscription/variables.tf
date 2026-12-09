variable "alias" { type = string }
variable "display_name" { type = string }

variable "billing_scope_id" {
  type        = string
  description = "Resource ID of the Microsoft Customer Agreement invoice section that will be billed for the subscription."
}

variable "tags" {
  description = "Azure resource tags supplied by the owning scope."
  type        = map(string)
  nullable    = false
}
