module "hosted_zone" {
    for_each            = { for zone in try(var.zone, []) : zone.route53_domain => zone }
    source              = "git::https://github.com/DNXLabs/terraform-aws-hostedzone?ref=0.2.0"
    route53_domain      = try(each.value.route53_domain)
}