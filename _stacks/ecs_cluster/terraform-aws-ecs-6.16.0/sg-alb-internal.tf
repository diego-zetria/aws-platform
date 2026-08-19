resource "aws_security_group" "alb_internal" {
  count = var.alb_internal ? 1 : 0

  name        = "ecs-${var.name}-lb-internal"
  description = "SG for ECS Internal ALB"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    {
      terraform = "true"
      Name      = "ecs-${var.name}-lb"
    },
  )
}

resource "aws_security_group_rule" "https_from_world_to_alb_internal" {
  count = var.alb_internal && !var.alb_internal_allow_vpc_access ? 1 : 0

  description       = "HTTPS ECS Internal ALB"
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.alb_internal[0].id
  cidr_blocks       = data.aws_subnet.private_subnets[*].cidr_block
}

resource "aws_security_group_rule" "http_from_world_to_alb_internal" {
  count = var.alb_internal && !var.alb_internal_allow_vpc_access ? 1 : 0

  description       = "HTTP ECS Internal ALB"
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  security_group_id = aws_security_group.alb_internal[0].id
  cidr_blocks       = data.aws_subnet.private_subnets[*].cidr_block
}

resource "aws_security_group_rule" "https_alb_test_listener_from_world_to_alb_internal" {
  count = var.alb_internal && var.alb_test_listener && !var.alb_internal_allow_vpc_access ? 1 : 0

  description       = "HTTPS ECS Internal ALB Test Listener"
  type              = "ingress"
  from_port         = 8443
  to_port           = 8443
  protocol          = "tcp"
  security_group_id = aws_security_group.alb_internal[0].id
  cidr_blocks       = data.aws_subnet.private_subnets[*].cidr_block
}

resource "aws_security_group_rule" "from_alb_internal_to_ecs_nodes" {
  count = var.alb_internal && !var.alb_internal_allow_vpc_access ? 1 : 0

  description              = "Traffic to ECS Nodes"
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  security_group_id        = aws_security_group.alb_internal[0].id
  source_security_group_id = aws_security_group.ecs_nodes.id
}

resource "aws_security_group_rule" "https_from_extras_sg_to_alb_internal" {
  count                      = var.alb_internal && length(var.alb_internal_allow_extra_sg) > 0 ? length(var.alb_internal_allow_extra_sg) : 0

  description                = "HTTPS ECS Internal ALB"
  type                       = "ingress"
  from_port                  = 443
  to_port                    = 443
  protocol                   = "tcp"
  security_group_id          = aws_security_group.alb_internal[0].id
  source_security_group_id   = var.alb_internal_allow_extra_sg[count.index]
}
resource "aws_security_group_rule" "https_alb_test_listener_from_extras_sg_to_alb_internal" {
  count                      = var.alb_internal && length(var.alb_internal_allow_extra_sg) > 0 ? length(var.alb_internal_allow_extra_sg) : 0

  description                = "HTTPS ECS Internal ALB Test Listener"
  type                       = "ingress"
  from_port                  = 8443
  to_port                    = 8443
  protocol                   = "tcp"
  security_group_id          = aws_security_group.alb_internal[0].id
  source_security_group_id   = var.alb_internal_allow_extra_sg[count.index]
}
resource "aws_security_group_rule" "https_from_vpc_to_alb_internal" {
  count                     = var.alb_internal && var.alb_internal_allow_vpc_access ? 1 : 0

  description                = "HTTPS ECS Internal ALB from VPC"
  type                       = "ingress"
  from_port                  = 443
  to_port                    = 443
  protocol                   = "tcp"
  security_group_id          = aws_security_group.alb_internal[0].id
  cidr_blocks                = [data.aws_vpc.selected.cidr_block]
}
resource "aws_security_group_rule" "http_from_vpc_to_alb_internal" {
  count                     = var.alb_internal && var.alb_internal_allow_vpc_access ? 1 : 0

  description                = "HTTPS ECS Internal ALB from VPC"
  type                       = "ingress"
  from_port                  = 80
  to_port                    = 80
  protocol                   = "tcp"
  security_group_id          = aws_security_group.alb_internal[0].id
  cidr_blocks                = [data.aws_vpc.selected.cidr_block]
}
resource "aws_security_group_rule" "https_alb_test_listener_from_vpc_to_alb_internal" {
  count                     = var.alb_internal && var.alb_internal_allow_vpc_access ? 1 : 0

  description                = "HTTPS ECS Internal ALB Test Listener from VPC"
  type                       = "ingress"
  from_port                  = 8443
  to_port                    = 8443
  protocol                   = "tcp"
  security_group_id          = aws_security_group.alb_internal[0].id
  cidr_blocks                = [data.aws_vpc.selected.cidr_block]
}
resource "aws_security_group_rule" "alb_internal_to_vpc" {
  count                     = var.alb_internal &&  var.alb_internal_allow_vpc_access ? 1 : 0

  description                = "From ALB Internal to VPC"
  type                       = "egress"
  from_port                  = 0
  to_port                    = 0
  protocol                  = "-1"
  security_group_id          = aws_security_group.alb_internal[0].id
  cidr_blocks                = [data.aws_vpc.selected.cidr_block]
}

resource "aws_security_group_rule" "ingress_custom" {
  for_each                 = var.alb_internal ? { for rule in var.ingress_rules : rule.name => rule } : {}

  type                     = "ingress"
  from_port                = each.value.from_port
  to_port                  = each.value.to_port
  protocol                 = each.value.protocol
  source_security_group_id = try(each.value.source_security_group_id, null)
  security_group_id        = aws_security_group.alb_internal[0].id
  cidr_blocks              = try(each.value.cidr_blocks, null)
  description              = try(each.value.description, "")
}

resource "aws_security_group_rule" "ingress_allow_all" {
  count = var.nlb_public_for_alb_internal ? 1 : 0
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "tcp"
  security_group_id        = aws_security_group.alb_internal[0].id
  cidr_blocks              = ["0.0.0.0/0"]
  description              = "Allow all outbound"
}
resource "aws_security_group_rule" "egress_allow_all" {
  count = var.nlb_public_for_alb_internal ? 1 : 0
  type                     = "egress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "tcp"
  security_group_id        = aws_security_group.alb_internal[0].id
  cidr_blocks              = ["0.0.0.0/0"]
  description              = "Allow all outbound"
}