module "workloads" {
  source = "../modules/azure-landing-zone"

  name                         = "workloads"
  display_name                 = "Workloads"
  connectivity_subscription_id = var.azure_subscription_id
  workload_subscription_ids = {
    feedbackhub-dev = module.feedbackhub_dev.subscription_id
    helpdesk-dev    = module.helpdesk_dev.subscription_id
  }
}
