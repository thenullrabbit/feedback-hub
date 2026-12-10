variable "workload_billing_scope_id" {
  description = "MCA invoice section resource ID for the workload subscriptions."
  type        = string
}

module "feedbackhub_dev" {
  source           = "../../modules/subscription"
  alias            = "feedbackhub-dev"
  display_name     = "Feedback Hub Dev"
  billing_scope_id = var.workload_billing_scope_id
  tags             = local.dev_tags["feedbackhub"]
}

output "feedbackhub_subscription_id" {
  value = module.feedbackhub_dev.subscription_id
}

module "helpdesk_dev" {
  source           = "../../modules/subscription"
  alias            = "helpdesk-dev"
  display_name     = "Helpdesk Dev"
  billing_scope_id = var.workload_billing_scope_id
  tags             = local.dev_tags["helpdesk"]
}

output "helpdesk_subscription_id" {
  value = module.helpdesk_dev.subscription_id
}
