output "azure_client_id" { value = module.azure_ci.client_id }

output "workloads_management_group_id" {
  value = module.workloads.id
}
