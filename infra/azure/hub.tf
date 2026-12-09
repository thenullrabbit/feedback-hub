module "hub" {
  source   = "./modules/network"
  name     = "vnet-connectivity-dev"
  group    = "rg-connectivity-dev"
  location = var.location
  cidr     = "10.40.0.0/16"
}
