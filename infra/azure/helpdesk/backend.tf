terraform {
  backend "s3" {
    key          = "helpdesk/workload/dev/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
