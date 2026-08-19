data "aws_route53_zone" "selected" {
  count        = var.hosted_zone_id == "" && var.alb_only && var.hostname_create ? 1 : 0
  name         = var.hosted_zone
  private_zone = var.hosted_zone_is_internal
}

resource "aws_route53_record" "hostnames" {
  count   = !var.hosted_zone_is_internal && var.alb_only && var.hostname_create && length(var.hostnames) != 0 ? length(var.hostnames) : 0
  zone_id = var.hosted_zone_id == "" ? data.aws_route53_zone.selected.*.zone_id[0] : var.hosted_zone_id
  name    = var.hostnames[count.index]
  type    = "A"

  alias {
    name                   = var.nlb_public_for_alb_internal_dns != "" ? var.nlb_public_for_alb_internal_dns : var.alb_dns_name
    zone_id                = var.nlb_public_for_alb_internal_dns != "" ? data.aws_lb.nlb[0].zone_id : data.aws_lb.alb[0].zone_id
    evaluate_target_health = false
  }
}

data "aws_lb" "alb" {
  count = var.alb_only && var.hostname_create ? 1 : 0
  arn  = var.alb_arn
}

# Get the NLB hosted zone ID if nlb_public_for_alb_internal is provided
data "aws_lb" "nlb" {
  count = var.alb_only && var.hostname_create && var.nlb_public_for_alb_internal_dns != "" ? 1 : 0
  arn   = "arn:aws:elasticloadbalancing:us-east-1:111111111111:loadbalancer/net/tarken-dev-nlb/6249e15ca1681d64" #var.nlb_public_for_alb_internal_arn
}

# resource "aws_route53_record" "hostnames" {
#   count   = !var.hosted_zone_is_internal && var.alb_only && var.hostname_create && length(var.hostnames) != 0 ? length(var.hostnames) : 0
#   zone_id = var.hosted_zone_id == "" ? data.aws_route53_zone.selected.*.zone_id[0] : var.hosted_zone_id
#   name    = var.hostnames[count.index]
#   type    = "CNAME"
#   ttl     = "300"
#   records = [var.alb_dns_name]
# }

data "aws_lb" "alb_selected" {
  count = var.hosted_zone_is_internal && var.alb_only && var.hostname_create && length(var.hostnames) != 0 ? length(var.hostnames) : 0
  name  = var.alb_name
}

resource "aws_route53_record" "hostnames_internal" {
  count   = var.hosted_zone_is_internal && var.alb_only && var.hostname_create && length(var.hostnames) != 0 ? length(var.hostnames) : 0
  zone_id = var.hosted_zone_id == "" ? data.aws_route53_zone.selected.*.zone_id[0] : var.hosted_zone_id
  name    = var.hostnames[count.index]
  type    = "A"
  alias {
    name                   = data.aws_lb.alb_selected.*.dns_name[0]
    zone_id                = data.aws_lb.alb_selected.*.zone_id[0]
    evaluate_target_health = true
  }
}
