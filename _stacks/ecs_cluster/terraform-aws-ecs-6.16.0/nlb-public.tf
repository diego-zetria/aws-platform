resource "aws_lb" "nlb_public" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    name               = "${var.name}-nlb"
    internal           = false
    load_balancer_type = "network"
    subnets            = var.public_subnet_ids
    enable_cross_zone_load_balancing = true
    security_groups = [
        aws_security_group.nlb_public[0].id,
    ]
}

resource "aws_lb_target_group" "alb_internal" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    name        = "${var.name}-alb-internal-tg"
    target_type = "alb"
    port        = 443
    protocol    = "TCP"
    vpc_id      = var.vpc_id
    health_check {
        matcher  = "200-499"
        path     = "/"
        protocol = "HTTPS"
    }
}

resource "aws_lb_target_group_attachment" "alb_internal_tg_attachment" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    target_group_arn  = aws_lb_target_group.alb_internal[0].arn
    target_id         = aws_lb.ecs_internal[0].id
    port              = 443
}

resource "aws_lb_listener" "https" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    load_balancer_arn = aws_lb.nlb_public[0].arn
    port              = 443
    protocol          = "TCP"
    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.alb_internal[0].arn
    }
}

resource "aws_security_group" "nlb_public" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    name        = "nlb-public-${var.name}"
    description = "SG for NLB Public"
    vpc_id      = var.vpc_id

    tags = merge(
        var.tags,
        {
        terraform = "true"
        Name      = "nlb-public-sg-${var.name}-nlb"
        },
    )
}

resource "aws_security_group_rule" "https_from_world_to_nlb_public" {
    count = var.nlb_public_for_alb_internal ? 1 : 0
    description       = "HTTPS From the world"
    type              = "ingress"
    from_port         = 443
    to_port           = 443
    protocol          = "tcp"
    security_group_id = aws_security_group.nlb_public[0].id
    cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "allow_all_outbound" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    description       = "Outbound to all"
    type              = "egress"
    from_port         = 0
    to_port           = 65535
    protocol          = "tcp"
    security_group_id = aws_security_group.nlb_public[0].id
    cidr_blocks       = ["0.0.0.0/0"]
}
resource "aws_lb_listener" "ecs_nlb_redirect_http_to_https" {
    count = var.nlb_public_for_alb_internal ? 1 : 0

    load_balancer_arn = aws_lb.nlb_public[0].arn
    port              = 80
    protocol          = "TCP"
    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.alb_internal[0].arn
    }
}