output "records" {
  description = "Map of created DNS records (hostname → FQDN)"
  value       = { for k, v in powerdns_record.this : k => v.name }
}
