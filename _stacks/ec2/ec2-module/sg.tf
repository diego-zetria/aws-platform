locals {
  port_rule = {
    for idx_port, port in var.ingress_ports_tcp : "${idx_port}" => port
  }

  port_rule_udp = {
    for idx_port, port in var.ingress_ports_udp : "${idx_port}" => port
  }

  port_rule_range = {
    for idx_range, range in var.ingress_ports_tcp_range : "${idx_range}" => range
  }
}

resource "aws_security_group" "ec2_sg" {
  name   = "ec2-${var.environment_name}-${var.name}"
  vpc_id = var.vpc_id
  tags = {
    Name = "ec2-${var.environment_name}-${var.name}"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group_rule" "ec2_local_inbound" {
  for_each          = length(var.cidr_blocks) > 0 ? local.port_rule : {}
  type              = "ingress"
  from_port         = each.value
  to_port           = each.value
  protocol          = "tcp"
  cidr_blocks       = var.cidr_blocks
  security_group_id = aws_security_group.ec2_sg.id
  description       = "Access from AWS Private Subnets"
}

resource "aws_security_group_rule" "ec2_local_inbound_udp" {
  for_each          = length(var.cidr_blocks) > 0 ? local.port_rule_udp : {}
  type              = "ingress"
  from_port         = each.value
  to_port           = each.value
  protocol          = "udp"
  cidr_blocks       = var.cidr_blocks
  security_group_id = aws_security_group.ec2_sg.id
  description       = "Access from AWS Private Subnets"
}

resource "aws_security_group_rule" "ec2_local_inbound_range" {
  for_each          = local.port_rule_range
  type              = "ingress"
  from_port         = each.value.initial_port
  to_port           = each.value.final_port
  protocol          = "tcp"
  cidr_blocks       = var.cidr_blocks
  security_group_id = aws_security_group.ec2_sg.id
  description       = "Access from AWS Private Subnets"
}

resource "aws_security_group_rule" "ec2_vpn_inbound" {
  count                    = var.source_security_group_id != "" ? length(local.port_rule) : 0
  type                     = "ingress"
  from_port                = local.port_rule[count.index]
  to_port                  = local.port_rule[count.index]
  protocol                 = "tcp"
  source_security_group_id = var.source_security_group_id
  security_group_id        = aws_security_group.ec2_sg.id
  description              = "Access from OpenVPN Network"
}

resource "aws_security_group_rule" "ingress" {
  for_each                 = { for rule in var.ingress_rules : rule.name => rule} 
  type                     = "ingress"
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  source_security_group_id = try(each.value.source_security_group_id, null)
  security_group_id        = aws_security_group.ec2_sg.id
  cidr_blocks              = try(each.value.cidr_blocks, null)
  description              = try(each.value.description, "")
}

resource "aws_security_group_rule" "ec2_vpn_inbound_udp" {
  count                    = var.source_security_group_id != "" ? length(local.port_rule_udp) : 0
  type                     = "ingress"
  from_port                = local.port_rule_udp[count.index]
  to_port                  = local.port_rule_udp[count.index]
  protocol                 = "udp"
  source_security_group_id = var.source_security_group_id
  security_group_id        = aws_security_group.ec2_sg.id
  description              = "Access from OpenVPN Network"
}

resource "aws_security_group_rule" "ec2_vpn_inbound_range" {
  count                    = var.source_security_group_id != "" ? length(local.port_rule_range) : 0
  type                     = "ingress"
  from_port                = local.port_rule_range[count.index].initial_port
  to_port                  = local.port_rule_range[count.index].final_port
  protocol                 = "tcp"
  source_security_group_id = var.source_security_group_id
  security_group_id        = aws_security_group.ec2_sg.id
  description              = "Access from OpenVPN Network"
}

resource "aws_security_group_rule" "ec2_all_outbound" {
  type              = "egress"
  from_port         = 0
  to_port           = 65535
  protocol          = "all"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ec2_sg.id
  description       = "Outbound All Traffic"
}
