output "records" {
  description = "Map of created DNS records (hostname → FQDN)"
  value       = { for k, v in cloudflare_record.this : k => v.hostname }
}
