moved {
  from = module.ci_state.aws_iam_openid_connect_provider.github
  to   = aws_iam_openid_connect_provider.github
}

moved {
  from = module.ci_state.aws_iam_role.ci
  to   = aws_iam_role.ci
}

moved {
  from = module.ci_state.aws_iam_role_policy.state
  to   = aws_iam_role_policy.state
}
