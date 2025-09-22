
variable "domain" {
  description = "S3 bucket name (typically the full domain, e.g., redirect.example.com)."
  type        = string
}

variable "redirects" {
  description = "Map of object key -> target URL for website redirects."
  type        = map(string)
  default     = {}
}

variable "index_suffix" {
  description = "Index document suffix."
  type        = string
  default     = "index.html"
}

variable "error_key" {
  description = "Error document key."
  type        = string
  default     = "error.html"
}

variable "create_dns_record" {
  description = "Whether to create a Route53 CNAME record to the website endpoint."
  type        = bool
  default     = false
}

variable "hosted_zone_name" {
  description = "The Route53 hosted zone name (e.g., example.com.) Required if create_dns_record = true."
  type        = string
  default     = null
}

variable "dns_ttl" {
  description = "TTL for the Route53 CNAME record."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default     = {}
}
