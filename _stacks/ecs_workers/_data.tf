data "aws_vpc" "selected" {
  tags = {
    Name = var.workers.vpc_name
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
    Name = "ecs-${var.workers.cluster_name}-nodes"
  }
}

data "aws_service_discovery_dns_namespace" "selected" {
  count = try(var.workers.cloudmap_ns_name, "") != "" ? 1 : 0
  name  = var.workers.cloudmap_ns_name
  type  = "DNS_PRIVATE"
}
