# Look up the hosted zone ID
data "aws_route53_zone" "this" {
    name         = var.zone_id
    private_zone = false
}