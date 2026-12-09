output "acr_login_server" {
  description = "Registry hostname for Feedback Hub image references."
  value       = one(module.acr[*].login_server)
}
