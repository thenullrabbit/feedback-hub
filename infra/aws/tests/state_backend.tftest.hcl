mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_data "aws_region" {
    defaults = { region = "eu-north-1" }
  }
}

run "ci_backend" {
  command = plan
  variables { state_key = "feedback-hub/foundation/test/terraform.tfstate" }

  assert {
    condition = (
      output.backend.bucket == "terraform-state-123456789012-eu-north-1" &&
      output.backend.key == var.state_key &&
      one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    )
    error_message = "CI must use the versioned state bucket for this account and region and the configured state key."
  }
}
