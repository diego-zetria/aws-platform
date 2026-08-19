data "aws_acm_certificate" "default" {
    domain   = var.ecs[0].domain_name
    statuses = ["ISSUED"]
}

data "aws_acm_certificate" "certificate_list" {
    for_each = toset(try(var.ecs[0].certificate_domains, []))
    domain   = each.value
    statuses = ["ISSUED"]
    most_recent = true
}
data "aws_vpc" "selected" {
  tags = {
    Name = var.ecs[0].vpc_name
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  tags = {
    Scheme = "public"
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  tags = {
    Scheme = "private"
  }
}

data "aws_subnets" "secure" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  tags = {
    Scheme = "secure"
  }
}