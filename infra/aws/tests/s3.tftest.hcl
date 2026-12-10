mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
  mock_data "aws_region" {
    defaults = { region = "eu-north-1" }
  }
}

variables {
  state_key           = "azure/foundation/test/terraform.tfstate"
  github_oidc_subject = "repo:example-org@1234/infra@5678:environment:azure"
}

run "ci_backend" {
  command = plan

  assert {
    condition = (
      output.backend.bucket == "terraform-state-123456789012-eu-north-1" &&
      output.backend.key == var.state_key &&
      one(aws_s3_bucket_versioning.terraform_state.versioning_configuration).status == "Enabled"
    )
    error_message = "CI must use the versioned state bucket for this account and region and the configured state key."
  }
}

run "reuse_provider" {
  command = plan
  variables { existing_github_oidc_provider_arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com" }
  assert {
    condition = (
      length(aws_iam_openid_connect_provider.github) == 0 &&
      one(jsondecode(aws_iam_role.ci.assume_role_policy).Statement).Principal.Federated == var.existing_github_oidc_provider_arn &&
      one(jsondecode(aws_iam_role.ci.assume_role_policy).Statement).Condition.StringEquals["token.actions.githubusercontent.com:sub"] == var.github_oidc_subject &&
      one([for s in jsondecode(aws_iam_role_policy.state.policy).Statement : s.Resource if s.Action == "s3:DeleteObject"]) == "arn:aws:s3:::terraform-state-123456789012-eu-north-1/${var.state_key}.tflock"
    )
    error_message = "Reuse the supplied provider, restrict GitHub trust to the configured subject, and scope deletion to the lock."
  }
}
run "create_provider" {
  command = plan
  assert {
    condition     = one(aws_iam_openid_connect_provider.github).url == "https://token.actions.githubusercontent.com" && one(one(aws_iam_openid_connect_provider.github).client_id_list) == "sts.amazonaws.com"
    error_message = "Create a GitHub OIDC provider with the STS audience when none is supplied."
  }
}
