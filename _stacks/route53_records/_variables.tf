variable "dns_records" {
    description = "List of DNS records to create"
    type = list(object({
        domain              = string
        type                = string
        ttl                 = optional(number)
        values              = optional(list(string))
        zone_id             = string
        set_identifier      = optional(string)
        health_check_id     = optional(string)
        alias               = optional(object({
        name                   = string
        zone_id                = string
        evaluate_target_health = bool
        }))
        weighted_routing_policy = optional(object({
        weight = number
        }))
        latency_routing_policy = optional(object({
        region = string
        }))
        geolocation_routing_policy = optional(object({
        continent   = optional(string)
        country     = optional(string)
        subdivision = optional(string)
        }))
        failover_routing_policy = optional(object({
        type = string
        }))
    }))
    default = []
}