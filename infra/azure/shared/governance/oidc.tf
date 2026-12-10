module "azure_ci" {
  source              = "../../modules/github-oidc"
  architect_object_id = var.architect_object_id
  subject             = "repo:thenullrabbit@127251087/feedback-hub@1484660386:environment:azure"
}
