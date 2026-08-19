resource "aws_lb_listener_rule" "green" {
  count = length(try(var.alb_listener_https_arn, "")) > 0 && var.create_eip == false && length(var.hostnames) > 0 ? 1 : 0

  listener_arn = var.alb_listener_https_arn

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.green[0].arn
  }

  dynamic "condition" {
    for_each = length(var.hostnames) > 0 ? [var.hostnames] : []
    content {
      host_header { values = toset(condition.value) }
    }
  }

  lifecycle {
    ignore_changes       = [action[0].target_group_arn]
  }

  priority = try(
    aws_lb_listener_rule.path_redirects[length(aws_lb_listener_rule.path_redirects) - 1].priority + 1,
    try(var.alb_priority != 0 ? var.alb_priority : null)
  )

  tags = merge(var.tags, { "Terraform" = true }, )
}

resource "aws_lb_listener_rule" "path_redirects" {
  count        = length(var.redirects)
  listener_arn = var.alb_listener_https_arn

  action {
    type = "redirect"

    redirect {
      path        = keys(var.redirects)[count.index]
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  condition {
    path_pattern {
      values = [values(var.redirects)[count.index]]
    }
  }
}

# Generate a random string to add it to the name of the Target Group
resource "random_string" "alb_prefix" {
  count = length(try(var.alb_listener_https_arn, "")) > 0 && var.create_eip == false && length(var.hostnames) > 0 ? 1 : 0
  length  = 4
  upper   = false
  special = false
}

resource "aws_lb_target_group" "green" {
  count = length(try(var.alb_listener_https_arn, "")) > 0 && var.create_eip == false && length(var.hostnames) > 0 ? 1 : 0

  name                 = try("${var.name}-gr-${random_string.alb_prefix[0].result}")
  port                 = var.port
  protocol             = var.protocol
  vpc_id               = var.vpc_id
  deregistration_delay = 10
  target_type          =  "instance"

  health_check {
    path                = var.healthcheck_path
    interval            = var.healthcheck_interval
    healthy_threshold   = var.healthy_threshold
    unhealthy_threshold = var.unhealthy_threshold
    timeout             = var.healthcheck_timeout
    matcher             = var.healthcheck_matcher
    protocol            = var.protocol
  }


  tags = merge(var.tags, { "Terraform" = true }, )
}

resource "aws_lb_target_group_attachment" "test" {
  count = length(try(var.alb_listener_https_arn, "")) > 0 && var.create_eip == false && length(var.hostnames) > 0 ? 1 : 0

  target_group_arn = aws_lb_target_group.green[0].arn
  target_id        = aws_instance.ec2.id
  port             = var.port
}

# resource "aws_lb_target_group" "blue" {
#   name                 = var.compat_keep_target_group_naming ? "${var.cluster_name}-${var.name}-bl" : format("%s-bl-%s", substr("${var.cluster_name}-${var.name}", 0, 24), random_string.alb_prefix.result)
#   port                 = var.port
#   protocol             = var.protocol
#   vpc_id               = var.vpc_id
#   deregistration_delay = 10
#   target_type          = var.launch_type == "FARGATE" ? "ip" : "instance"

#   health_check {
#     path                = var.healthcheck_path
#     interval            = var.healthcheck_interval
#     healthy_threshold   = var.healthy_threshold
#     unhealthy_threshold = var.unhealthy_threshold
#     timeout             = var.healthcheck_timeout
#     matcher             = var.healthcheck_matcher
#     protocol            = var.protocol
#   }

#   dynamic "stickiness" {
#     for_each = var.dynamic_stickiness
#     iterator = stickiness

#     content {
#       cookie_duration = stickiness.value.cookie_duration
#       cookie_name     = stickiness.value.cookie_name
#       type            = stickiness.value.type
#     }
#   }

#   tags = merge(var.tags, { "Terraform" = true }, )
# }
