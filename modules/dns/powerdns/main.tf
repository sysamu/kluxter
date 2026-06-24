# ─────────────────────────────────────────────
# Safety check: abort if records already exist with different IPs
# ─────────────────────────────────────────────
data "http" "zone_export" {
  count = var.safety_check ? 1 : 0

  url = "${var.server_url}/api/v1/servers/localhost/zones/${var.zone}."

  request_headers = {
    X-API-Key = var.api_key
  }
}

locals {
  zone_data    = var.safety_check ? jsondecode(data.http.zone_export[0].response_body) : { rrsets = [] }
  zone_records = try(local.zone_data.rrsets, [])

  existing_a_records = {
    for rrset in local.zone_records :
    rrset.name => [for r in rrset.records : r.content]
    if rrset.type == "A"
  }
}

resource "null_resource" "safety_gate" {
  for_each = var.safety_check ? var.records : {}

  lifecycle {
    precondition {
      condition = (
        !contains(keys(local.existing_a_records), "${each.key}.${var.zone}.") ||
        contains(local.existing_a_records["${each.key}.${var.zone}."], each.value)
      )
      error_message = "ABORT: ${each.key}.${var.zone} already has an A record pointing to ${try(join(", ", local.existing_a_records["${each.key}.${var.zone}."]), "unknown")} — we want ${each.value}. Refusing to overwrite."
    }
  }
}

# ─────────────────────────────────────────────
# Create A records
# ─────────────────────────────────────────────
resource "powerdns_record" "this" {
  for_each = var.records

  zone    = "${var.zone}."
  name    = "${each.key}.${var.zone}."
  type    = "A"
  ttl     = var.ttl
  records = [each.value]
}
