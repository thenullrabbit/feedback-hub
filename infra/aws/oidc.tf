# Terraform keeps a record of the Azure network resources it manages in an AWS S3 bucket.
# When the GitHub Actions workflow runs, it needs to read and update that record.
# GitHub gives the job a short-lived identity token (OIDC). AWS checks that the token
# matches the trusted repository and environment, then grants temporary access to S3.
# The job locks the state while it works so two runs cannot update it at the same time.
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  bucket_arn = "arn:aws:s3:::${aws_s3_bucket.terraform_state.bucket}"
  state_arn  = "${local.bucket_arn}/${var.state_key}"
  lock_arn   = "${local.state_arn}.tflock"
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.existing_github_oidc_provider_arn == null ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "ci" {
  name = "azure-foundation-state-ci"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = var.existing_github_oidc_provider_arn == null ? aws_iam_openid_connect_provider.github[0].arn : var.existing_github_oidc_provider_arn }
      Condition = { StringEquals = {
        "token.actions.githubusercontent.com:sub" = var.github_oidc_subject
        "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
      } }
    }]
  })
}

resource "aws_iam_role_policy" "state" {
  name = "AzureFoundationStateAccess"
  role = aws_iam_role.ci.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListStateBucket"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = local.bucket_arn
      },
      {
        Sid      = "ReadWriteFoundationStateAndLock"
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = [local.state_arn, local.lock_arn]
      },
      { Sid = "ReleaseFoundationLock", Effect = "Allow", Action = "s3:DeleteObject", Resource = local.lock_arn }
    ]
  })
}
