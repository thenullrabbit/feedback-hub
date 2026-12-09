resource "azurerm_private_dns_zone" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = var.virtual_network_links

  name                 = each.key
  private_dns_zone_id  = azurerm_private_dns_zone.this.id
  virtual_network_id   = each.value.virtual_network_id
  registration_enabled = each.value.registration_enabled
  tags                 = var.tags
}

resource "azurerm_private_dns_a_record" "this" {
  for_each = var.a_records

  name                = each.key
  private_dns_zone_id = azurerm_private_dns_zone.this.id
  ttl                 = each.value.ttl
  records             = each.value.addresses
  tags                = var.tags
}

resource "azurerm_private_dns_cname_record" "this" {
  for_each = var.cname_records

  name                = each.key
  private_dns_zone_id = azurerm_private_dns_zone.this.id
  ttl                 = each.value.ttl
  record              = each.value.target
  tags                = var.tags
}
