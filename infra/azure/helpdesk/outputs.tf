output "smoke_test_url" {
  value = one(module.smoke_test[*].url)
}
