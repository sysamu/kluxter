variable "zone_id" {
  description = "Cloudflare zone ID"
  type        = string
}

variable "records" {
  description = "Map of hostname → IP to create A records for"
  type        = map(string)
}

variable "ttl" {
  description = "TTL for DNS records (1 = auto)"
  type        = number
  default     = 1
}

variable "proxied" {
  description = "Whether to proxy traffic through Cloudflare (usually false for internal IPs)"
  type        = bool
  default     = false
}
