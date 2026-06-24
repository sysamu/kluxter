resource "cloudflare_record" "this" {
  for_each = var.records

  zone_id = var.zone_id
  name    = each.key
  content = each.value
  type    = "A"
  ttl     = var.ttl
  proxied = var.proxied
}
