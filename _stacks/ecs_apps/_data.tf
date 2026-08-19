data "aws_vpc" "selected" {
  tags = {
    Name = var.ecs_apps.vpc_name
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

data "aws_security_groups" "selected" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  tags = {
    Name = "ecs-${var.ecs_apps.cluster_name}-nodes"
  }
}

data "aws_service_discovery_dns_namespace" "selected" {
  count = try(var.ecs_apps.cloudmap_ns_name, "") != "" ? 1 : 0
  name  = var.ecs_apps.cloudmap_ns_name
  type  = "DNS_PRIVATE"
}
