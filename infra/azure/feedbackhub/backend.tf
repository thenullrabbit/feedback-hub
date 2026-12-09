terraform {
  backend "s3" {
    key          = "feedback-hub/workload/dev/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
