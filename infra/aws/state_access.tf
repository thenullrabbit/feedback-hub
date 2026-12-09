data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  # GitHub includes the immutable owner and repository IDs in this repository’s OIDC subject.
  subject = "repo:thenullrabbit@127251087/feedback-hub@1484660386:environment:azure"
}

module "ci_state" {
  source                = "./modules/state-access"
  bucket                = aws_s3_bucket.terraform_state.bucket
  state_key             = var.state_key
  subject               = local.subject
  existing_provider_arn = var.existing_github_oidc_provider_arn
}
