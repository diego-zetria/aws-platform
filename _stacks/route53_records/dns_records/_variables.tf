variable "domain" {
  description = "The domain name for the record"
  type        = string
}

variable "record_type" {
  description = "The record type (A, AAAA, CNAME, MX, etc.)"
  type        = string
}

variable "ttl" {
  description = "The TTL for the record"
  type        = number
  default     = null
}

variable "records" {
  description = "The record values"
  type        = list(string)
  default     = null
}

variable "zone_id" {
  description = "The domain name of the hosted zone (module will look up the actual zone ID)"
  type        = string
}

variable "set_identifier" {
  description = "Unique identifier for routing policies"
  type        = string
  default     = null
}

variable "health_check_id" {
  description = "ID of health check for the record"
  type        = string
  default     = null
}

variable "alias_attributes" {
  description = "Alias record configuration"
  type = object({
    name                   = string
    zone_id                = string
    evaluate_target_health = bool
  })
  default = null
}

variable "weighted_routing_policy" {
  description = "Weighted routing policy configuration"
  type = object({
    weight = number
  })
  default = null
}

variable "latency_routing_policy" {
  description = "Latency routing policy configuration"
  type = object({
    region = string
  })
  default = null
}

variable "geolocation_routing_policy" {
  description = "Geolocation routing policy configuration"
  type = object({
    continent   = optional(string)
    country     = optional(string)
    subdivision = optional(string)
  })
  default = null
}

variable "failover_routing_policy" {
  description = "Failover routing policy configuration"
  type = object({
    type = string
  })
  default = null
}