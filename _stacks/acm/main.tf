module "acm_certificate" {
    for_each = { for idx, certificate in var.certificates : idx => certificate }
    source   = "git::https://github.com/DNXLabs/terraform-aws-acm-certificate?ref=0.3.1"

    domain_names             = try(each.value.domain_names, ["example.com", "*.example.com"])
    validation_method        = try(each.value.validation_method, "DNS")
    create_validation_record = try(each.value.create_validation_record, false)
    hosted_zone_id           = try(data.aws_route53_zone.selected[each.key].zone_id)
}

data "aws_route53_zone" "selected" {
    for_each = { for idx, certificate in var.certificates : idx => certificate }

    name         = each.value.domain_names[0]
    private_zone = false
}