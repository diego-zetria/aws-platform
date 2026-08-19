resource "aws_service_discovery_service" "this" {
    count = var.service_discovery_ns != "" ? 1 : 0
    name        = var.name
    description = "Service discovery for ${var.name} service on ${var.cluster_name} ECS Cluster"
    dns_config {
        namespace_id   = var.service_discovery_ns
        routing_policy = "MULTIVALUE"
        dns_records {
            ttl  = 10
            type = "A"
        }
    }
    # health_check_config {
    #     type              = "HTTP"
    #     resource_path     = var.healthcheck_path
    #     failure_threshold = var.healthy_threshold
    # }
}
