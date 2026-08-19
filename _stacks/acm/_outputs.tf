output "certificate_arns" {
    value = { for key, acm in module.acm_certificate : key => acm.arn }
    description = "Map of ACM certificate ARNs indexed by certificate identifier."
}
