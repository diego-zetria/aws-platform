module "ses" {
    for_each                                        = { for ses in try(var.ses, []) : ses.domain => ses }
    source                                          = "git::https://github.com/DNXLabs/terraform-aws-ses.git?ref=1.1.0"

    create_amazonses_verification_record            = try(each.value.create_amazonses_verification_record, true)
    create_domain_mail_from                         = try(each.value.create_domain_mail_from, true)
    create_domain_mail_from_mx                      = try(each.value.create_domain_mail_from_mx, true)
    create_domain_mail_from_txt                     = try(each.value.create_domain_mail_from_txt, true)
    domain                                          = try(each.value.domain, "")
    is_route53                                      = try(each.value.is_route53, true)
}