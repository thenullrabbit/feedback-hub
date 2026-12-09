module "acr_storage_alert" {
  source = "../modules/monitoring"
  count  = var.enable_acr && var.acr_storage_alert != null ? 1 : 0

  name                = "feedbackhub-dev-acr-storage"
  short_name          = "acr-storage"
  resource_group_name = data.azurerm_resource_group.workload[0].name
  target_resource_id  = module.acr[0].id
  email_address       = var.acr_storage_alert.email_address
  enabled             = var.acr_storage_alert.enabled
  tags                = local.tags

  metric = {
    namespace = "Microsoft.ContainerRegistry/registries"
    name      = "StorageUsed"
    # 8 GiB is 80% of the Basic registry's 10 GiB of included storage.
    threshold   = 8 * 1024 * 1024 * 1024
    frequency   = "PT30M"
    window_size = "PT1H"
  }
}
