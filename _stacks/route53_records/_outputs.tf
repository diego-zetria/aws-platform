# Output the created records
output "records" {
  description = "Map of created DNS records"
  value = {
    for domain, record in module.dns_records : domain => record.record_details
  }
}