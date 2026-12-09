mock_provider "aws" {}

variables {
  subject               = "repo:example/project:environment:azure"
  bucket                = "test-state"
  state_key             = "dev/terraform.tfstate"
  existing_provider_arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
}

run "reuse_provider" {
  command = plan
  assert {
    condition = (
      length(aws_iam_openid_connect_provider.github) == 0 &&
      one(jsondecode(aws_iam_role.ci.assume_role_policy).Statement).Principal.Federated == var.existing_provider_arn &&
      one(jsondecode(aws_iam_role.ci.assume_role_policy).Statement).Condition.StringEquals["token.actions.githubusercontent.com:sub"] == var.subject &&
      one([for s in jsondecode(aws_iam_role_policy.state.policy).Statement : s.Resource if s.Action == "s3:DeleteObject"]) == "arn:aws:s3:::${var.bucket}/${var.state_key}.tflock"
    )
    error_message = "Reuse the supplied provider, restrict GitHub trust to the configured subject, and scope deletion to the lock."
  }
}
run "create_provider" {
  command = plan
  variables { existing_provider_arn = null }
  assert {
    condition     = one(aws_iam_openid_connect_provider.github).url == "https://token.actions.githubusercontent.com" && one(one(aws_iam_openid_connect_provider.github).client_id_list) == "sts.amazonaws.com"
    error_message = "Create a GitHub OIDC provider with the STS audience when none is supplied."
  }
}
