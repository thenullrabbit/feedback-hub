module "team" {
  source              = "./modules/identity"
  resource_group_id   = module.workload.resource_group_id
  developer_object_id = var.developer_object_id
  devops_upn          = var.devops_upn
}
