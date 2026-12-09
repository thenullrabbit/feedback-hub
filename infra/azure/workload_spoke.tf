module "workload" {
  source  = "./modules/network"
  name    = "vnet-feedbackhub-dev"
  group   = "rg-feedbackhub-dev"
  cidr    = "10.20.0.0/16"
  subnets = { workload = "10.20.1.0/24" }
  tags    = local.dev_tags.feedbackhub
}
