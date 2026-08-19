# resource "aws_route53_record" "ec2_dns_name" {
#   count = var.hostname_create ? 1 : 0

#   zone_id = data.aws_route53_zone.hosted_zone[0].zone_id
#   name    = var.hostname
#   type    = "A"
#   ttl     = "300"
#   records = [
#     var.create_eip && length(aws_eip.elastic) > 0 ? aws_eip.elastic[0].public_ip : aws_instance.ec2.private_ip
#   ]
# }

# resource "aws_route53_record" "ec2_dns_name_list" {
#     for_each = { for k, v in var.hostnames : v => v if length(var.hostnames) > 0 }
    
#     zone_id = data.aws_route53_zone.hosted_zone[0].zone_id
#     name    = each.value
#     type    = "A"
#     ttl     = "300"
#     records = [
#         var.create_eip && length(aws_eip.elastic) > 0 ? aws_eip.elastic[0].public_ip : aws_instance.ec2.private_ip
#     ]
# }

# resource "aws_route53_record" "ec2_dns_name_list" {
#     for_each = { for k, v in var.hostnames : v => v if length(var.hostnames) > 0 }

#     zone_id = data.aws_route53_zone.hosted_zone.zone_id
#     name    = each.value
#     type    = "A"
#     ttl     = "300"

#     records = [
#         var.create_eip ? aws_eip.elastic[0].public_ip :
#         length(try(var.alb_dns_name, "")) > 0 ? var.alb_dns_name :
#         [aws_instance.ec2.private_ip]
#     ]
# }

resource "aws_route53_record" "ec2_dns_name_list" {
    for_each = { for k, v in var.hostnames : v => v if length(var.hostnames) > 0 }

    zone_id = data.aws_route53_zone.hosted_zone.zone_id
    name    = each.value
    ttl     = "300"
    type = var.create_eip || length(try(var.alb_dns_name, [])) == 0 ? "A" : "CNAME"

    records = [
        var.create_eip && length(aws_eip.elastic) > 0 ? aws_eip.elastic[0].public_ip :
        length(try(var.alb_dns_name, [])) > 0 ? var.alb_dns_name[0] :
        aws_instance.ec2.private_ip
    ]
}
