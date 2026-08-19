output "record_details" {
    description = "Details of the created DNS record"
    value = {
        name    = aws_route53_record.this.name
        type    = aws_route53_record.this.type
        zone_id = aws_route53_record.this.zone_id
        fqdn    = aws_route53_record.this.fqdn
    }
}