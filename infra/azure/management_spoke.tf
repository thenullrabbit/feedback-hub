module "management" {
  source = "./modules/network"
  name   = "vnet-management-dev"
  group  = "rg-connectivity-dev"
  cidr   = "10.30.0.0/16"
  tags   = local.dev_tags.connectivity
}
