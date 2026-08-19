resource "aws_service_discovery_service" "this" {
    count = var.service_discovery_ns != "" ? 1 : 0
    name        = var.name
    description = "Service discovery for ${var.name} service on ${var.cluster_name} ECS Cluster"
    dns_config {
        namespace_id   = var.service_discovery_ns
        routing_policy = "MULTIVALUE"
        dns_records {
            ttl  = 60
            type = "A"
        }
    }
}
