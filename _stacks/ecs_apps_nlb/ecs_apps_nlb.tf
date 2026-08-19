module "ecs_apps_nlb" {
  for_each = { for app in var.apps_nlb : app.name => app }
  source                                    = "git::https://github.com/DNXLabs/terraform-aws-ecs-app-nlb.git?ref=1.12.0"
  name                                      = each.value.name
  cluster_name                              = each.value.cluster_name
  image                                     = try(each.value.image)
  container_port                            = try(each.value.container_port, 80)
  ports                                     = try(each.value.ports, [])
  port                                      = try(each.value.container_port, 80)
  cpu                                       = try(each.value.cpu, 256)
  memory                                    = try(each.value.memory, 512)
  autoscaling_cpu                           = try(each.value.autoscaling_cpu, true)
  autoscaling_min                           = try(each.value.autoscaling_min, 1)
  autoscaling_max                           = try(each.value.autoscaling_max, 1)
  alarm_prefix                              = each.value.alarm_prefix
  task_role_arn                             = each.value.task_role_arn
  service_role_arn                          = each.value.service_role_arn
  hostname                                  = try(each.value.hostnames, "")
  hostname_create                           = try(each.value.hostname_create, false)
  hosted_zone                               = try(each.value.hosted_zone, "")
  vpc_id                                    = each.value.vpc_id
  subnets                                   = each.value.private_subnets
  nlb_subnets_ids                           = each.value.private_subnets
  service_health_check_grace_period_seconds = try(each.value.service_health_check_grace_period_seconds, 60)
  nlb_internal                              = try(each.value.nlb_internal, true)
  nlb                                       = try(each.value.nlb, true)
  launch_type                               = try(each.value.launch_type, "EC2")
  network_mode                              = try(each.value.launch_type, "EC2") == "FARGATE" ? "awsvpc" : null
  security_groups                           = try(each.value.security_groups, [])
  efs_mapping                               = try(each.value.efs_mapping, {})
}
