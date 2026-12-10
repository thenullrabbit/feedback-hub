locals {
  dev_tags = jsondecode(file("${path.module}/../../dev-tags.json"))
}
