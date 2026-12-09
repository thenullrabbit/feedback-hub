locals {
  bucket_arn = "arn:aws:s3:::${var.bucket}"
  state_arn  = "${local.bucket_arn}/${var.state_key}"
  lock_arn   = "${local.state_arn}.tflock"
}

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.existing_provider_arn == null ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "ci" {
  name = "feedbackhub-foundation-ci"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = var.existing_provider_arn == null ? aws_iam_openid_connect_provider.github[0].arn : var.existing_provider_arn }
      Condition = { StringEquals = {
        "token.actions.githubusercontent.com:sub" = var.subject
        "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
      } }
    }]
  })
}

resource "aws_iam_role_policy" "state" {
  name = "FeedbackHubFoundationState"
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
