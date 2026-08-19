module "cloudmap" {
    for_each                        = { for cloudmap in var.cloudmap : cloudmap.namespace_name => cloudmap }
    source                          = "./cloudmap"

    namespace_name                  = try(each.value.namespace_name, "default")
    vpc_id                          = try(data.aws_vpc.selected[each.key].id, each.value.vpc_name)
    service_names                   = try(each.value.service_names)
    create_private_dns_namespace    = try(each.value.create_private_dns_namespace, true)
    tags                            = try(each.value.tags, {})
}