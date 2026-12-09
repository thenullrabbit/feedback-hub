module "budget" {
  source = "../modules/cost"
  count  = var.budget_start_month == null ? 0 : 1

  name            = "feedbackhub-dev-monthly"
  subscription_id = var.feedbackhub_subscription_id
  monthly_amount  = var.monthly_budget
  alert_emails    = var.budget_alert_emails
  start_month     = var.budget_start_month
}
