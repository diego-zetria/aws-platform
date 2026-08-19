resource "aws_iam_openid_connect_provider" "default" {
    for_each                    = { for openid_connect_provider in var.openid_connect_provider : openid_connect_provider.name => openid_connect_provider }

    url                         = try(each.value.url, "")
    client_id_list              = try(each.value.client_id_list, [])
    thumbprint_list             = try(each.value.thumbprint_list, [])
    tags                        = try(each.value.tags, {})
}