output "backend" {
  description = "Backend settings for the Azure Terraform configuration."
  value = {
    bucket              = aws_s3_bucket.terraform_state.bucket
    region              = data.aws_region.current.region
    key                 = local.state_key
    allowed_account_ids = [data.aws_caller_identity.current.account_id]
  }
}

output "aws_role_arn" { value = module.ci_state.role_arn }

output "azure_client_id" { value = module.azure_ci.client_id }
