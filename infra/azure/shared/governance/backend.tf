terraform {
  backend "s3" {
    key          = "platform/bootstrap/azure/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
