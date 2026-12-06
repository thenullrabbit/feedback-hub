output "backend" {
  description = "Backend settings for the Azure Terraform configuration."
  value = {
    bucket              = aws_s3_bucket.terraform_state.bucket
    region              = data.aws_region.current.region
    key                 = "azure/${var.resource_group_name}/terraform.tfstate"
    allowed_account_ids = [data.aws_caller_identity.current.account_id]
  }
}
