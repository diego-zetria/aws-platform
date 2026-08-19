module "dns_records" {
    for_each = { for record in try(var.dns_records, []) : "${record.domain}_${record.type}" => record }
    source   = "./dns_records"
    
    domain              = each.value.domain
    record_type         = each.value.type
    ttl                 = try(each.value.ttl, null)
    records             = try(each.value.values, null)
    zone_id             = each.value.zone_id
    set_identifier      = try(each.value.set_identifier, null)
    health_check_id     = try(each.value.health_check_id, null)
    
    # Optional route53 record configurations
    alias_attributes                = try(each.value.alias, null)
    weighted_routing_policy         = try(each.value.weighted_routing_policy, null)
    latency_routing_policy          = try(each.value.latency_routing_policy, null)
    geolocation_routing_policy      = try(each.value.geolocation_routing_policy, null)
    failover_routing_policy         = try(each.value.failover_routing_policy, null)
}