output "hosted_zone_domains" {
    value = { for key, hosted_zone in module.hosted_zone : key => hosted_zone.route53_domain }
    description = "The Route53 domain names for all hosted zones."
}

output "hosted_zone_nameservers" {
    value = { for key, hosted_zone in module.hosted_zone : key => hosted_zone.route53_zone_ns }
    description = "The Route53 nameservers for all hosted zones."
}

# output "acm_domain_names" {
#     value = [
#         for hosted_zone in module.hosted_zone :
#         [
#         hosted_zone.route53_domain,
#         "*.${hosted_zone.route53_domain}"
#         ]
#     ]
#     description = "List of domain names for ACM module, including primary and wildcard domains."
# }


output "acm_domain_names_flat" {
    value = flatten([
        for hosted_zone in module.hosted_zone :
        [
        hosted_zone.route53_domain,
        "*.${hosted_zone.route53_domain}"
        ]
    ])
    description = "Flat list of domain names for ACM module."
}

output "acm_domain_names_by_zone" {
    value = {
        for key, hosted_zone in module.hosted_zone :
        key => [
            hosted_zone.route53_domain,
            "*.${hosted_zone.route53_domain}"
        ]
    }
    description = "Domain names for ACM module grouped by hosted zone."
}
