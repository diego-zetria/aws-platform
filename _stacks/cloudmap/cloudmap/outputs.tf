output "private_ns_id" {
  description = "The ID of the private DNS namespace"
  value       = aws_service_discovery_private_dns_namespace.this[0].id
}
output "private_ns_arn" {
  description = "The ARN of the private DNS namespace"
  value       = aws_service_discovery_private_dns_namespace.this[0].arn
}
output "service_discovery_arn" {
  description = "The ARN of the Service Discovery"
  value = {
    for k,sd in aws_service_discovery_service.this : k => sd.arn
  }
}
