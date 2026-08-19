output "alb_id" {
  value = aws_lb.ec2.*.id
}

output "alb_arn" {
  value = aws_lb.ec2.*.arn
}

output "alb_dns_name" {
  value = aws_lb.ec2.*.dns_name
}

output "alb_zone_id" {
  value = aws_lb.ec2.*.zone_id
}
output "alb_listener_https_arn" {
  value = try(aws_lb_listener.ec2_https[0].arn, "")
}

output "alb_listener_test_traffic_arn" {
  value = try(aws_lb_listener.ec2_test_https[0].arn, "")
}
output "alb_secgrp_id" {
  value = aws_security_group.alb.*.id
}
