variable "zone" {
  description = "DNS zone (e.g. example.com)"
  type        = string
}

variable "records" {
  description = "Map of hostname → IP to create A records for"
  type        = map(string)
}

variable "ttl" {
  description = "TTL for DNS records"
  type        = number
  default     = 300
}

variable "server_url" {
  description = "PowerDNS API URL (e.g. http://dns.example.com:8081)"
  type        = string
}

variable "api_key" {
  description = "PowerDNS API key"
  type        = string
  sensitive   = true
}

variable "safety_check" {
  description = "Query the zone before creating records and abort if any record already exists with a different IP"
  type        = bool
  default     = true
}
