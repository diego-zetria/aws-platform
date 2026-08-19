# data "aws_subnet" "selected" {
#     id = var.subnet_id
# }

# data "aws_subnet" "selected" {
#     id = var.subnet_id
# }

# data "aws_route53_zone" "hosted_zone" {
#     count        = var.hostname_create ? 1 : 0
#     name         = var.hosted_zone
#     private_zone = var.private_zone_hosted_zone
# }

data "aws_acm_certificate" "issued" {
    domain   = var.hosted_zone
    statuses = ["ISSUED"]
}

data "aws_subnets" "public" {
    filter {
        name   = "vpc-id"
        values = [var.vpc_id]
    }

    filter {
        name   = "tag:Scheme"
        values = ["public"]
    }
}

#"Scheme"  = "public" private secure