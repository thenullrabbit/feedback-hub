module "hub" {
  source = "../../modules/network"
  name   = "vnet-connectivity-dev"
  group  = "rg-connectivity-dev"
  cidr   = "10.40.0.0/16"
  tags   = local.dev_tags.connectivity
}
