module "ecs_app" {
  for_each = { for app in var.ecs_apps.apps : app.name => app }
  source                                    = "./terraform-aws-ecs-app-7.3.0"

  name                                      = try(each.value.name, "app")
  cluster_name                              = try(var.ecs_apps.cluster_name)
  image                                     = try(each.value.image, "nginx")
  container_port                            = try(var.ecs_apps.container_port, each.value.container_port, 80)
  protocol                                  = try(each.value.container_protocol, "HTTP")
  cpu                                       = try(each.value.cpu, 256)
  memory                                    = try(each.value.memory, 512)
  autoscaling_cpu                           = try(each.value.autoscaling_cpu, true)
  autoscaling_max                           = try(each.value.autoscaling_max, 3)
  autoscaling_memory                        = try(each.value.autoscaling_memory, true)
  autoscaling_min                           = try(each.value.autoscaling_min, 0)
  autoscaling_target_cpu                    = try(each.value.autoscaling_target_cpu, 50)
  autoscaling_target_memory                 = try(each.value.autoscaling_target_memory, 90)
  autoscaling_scale_in_cooldown             = try(each.value.autoscaling_scale_in_cooldown, 300)
  hostnames                                 = try(each.value.hostnames, [])
  hostname_create                           = try(each.value.hostname_create, false)
  hosted_zone                               = try(each.value.hosted_zone, var.ecs_apps.hosted_zone, "")
  hosted_zone_id                            = try(each.value.hosted_zone_id, "")
  hosted_zone_is_internal                   = try(each.value.hosted_zone_is_internal, false)
  healthcheck_path                          = try(var.ecs_apps.healthcheck_path, each.value.healthcheck_path, "/")
  healthcheck_matcher                       = try(each.value.healthcheck_matcher, "200-499")
  service_health_check_grace_period_seconds = try(each.value.service_health_check_grace_period_seconds, 30)
  healthcheck_interval                      = try(each.value.healthcheck_interval, 40)
  healthcheck_timeout                       = try(each.value.healthcheck_timeout, 30)
  healthy_threshold                         = try(each.value.healthy_threshold, 3)
  unhealthy_threshold                       = try(each.value.unhealthy_threshold, 3)
  alb_only                                  = try(each.value.alb_only, true)
  launch_type                               = try(each.value.launch_type, "FARGATE")
  fargate_spot                              = try(each.value.fargate_spot, true)
  network_mode                              = try(each.value.launch_type, "EC2") == "FARGATE" ? "awsvpc" : null
  task_role_policies                        = try(each.value.task_role_policies, [])
  task_role_policies_managed                = try(each.value.task_role_policies_managed, [])
  static_variables                          = try(each.value.static_variables, {})
  ssm_variables                             = try(each.value.ssm_variables, {})
  efs_mapping                               = try(each.value.efs_mapping, {})
  volume_mapping                            = try(each.value.volume_mapping, {})
  security_groups                           = try(var.ecs_apps.security_groups, [])
  enable_schedule                           = try(each.value.enable_schedule, var.ecs_apps.enable_schedule, false)
  schedule_cron_stop                        = try(var.ecs_apps.schedule_cron_stop, "")
  schedule_cron_start                       = try(var.ecs_apps.schedule_cron_start, "")
  autoscaling_max_out                       = try(each.value.autoscaling_max_out, var.ecs_apps.autoscaling_max_out, 0)
  autoscaling_min_out                       = try(each.value.autoscaling_min_out, var.ecs_apps.autoscaling_min_out, 0)
  enable_codedeploy                         = try(each.value.enable_codedeploy, true)
  codedeploy_role_arn                       = try(var.ecs_apps.codedeploy_role_arn, null)
  codedeploy_wait_time_for_termination      = try(each.value.codedeploy_wait_time_for_termination, var.ecs_apps.codedeploy_wait_time_for_termination, 0)
  alb_custom_rules                          = try(each.value.alb_custom_rules, [])
  alarm_sns_topics                          = try(each.value.alarm_sns_topics, var.ecs_apps.alarm_sns_topics, "")
  vpc_id                                    = try(data.aws_vpc.selected.id, var.ecs_apps.vpc_id)
  autoscaling_custom                        = try(each.value.autoscaling_custom, [])
  dynamic_stickiness                        = try(var.ecs_apps.dynamic_stickiness, [])
  service_discovery_ns                      = try(length(data.aws_service_discovery_dns_namespace.selected) > 0 ? data.aws_service_discovery_dns_namespace.selected[0].id : "", var.ecs_apps.service_discovery_ns, "")
  # service_discovery_ns                      = try(each.value.service_discovery_ns, var.ecs_apps.service_discovery_ns, "")
  labels                                    = try(each.value.labels, {})
  command                                   = try(each.value.command, null)
  deployment_controller_type                = try(each.value.deployment_controller_type, "CODE_DEPLOY")
  nlb_public_for_alb_internal_dns           = try(each.value.nlb_public_for_alb_internal_dns, var.ecs_apps.nlb_public_for_alb_internal_dns, "")
  tags                                      = try(var.ecs_apps.tags, each.value.tags, {})
  create_shared_log_policy                  = try(each.value.create_shared_log_policy, var.ecs_apps.create_shared_log_policy, true)
  subnets                                   = try(
    length(each.value.subnets) > 0 ? each.value.subnets : var.ecs_apps.subnets,
    var.ecs_apps.subnets
  )
  alb_arn                                   = try(
    each.value.alb_type == "EXTERNAL" ? var.ecs_apps.alb_arn :
    each.value.alb_type == "INTERNAL" ? var.ecs_apps.alb_internal_arn :
    each.value.alb_arn,
    var.ecs_apps.alb_public
  )
  alb_dns_name                              = try(
    each.value.alb_type == "EXTERNAL" ? var.ecs_apps.alb_dns_name :
    each.value.alb_type == "INTERNAL" ? var.ecs_apps.alb_internal_dns_name :
    each.value.alb_dns_name,
    var.ecs_apps.alb_dns_name
  )
  alb_listener_https_arn                    = try(
    each.value.alb_type == "EXTERNAL" ? var.ecs_apps.alb_listener_https_arn :
    each.value.alb_type == "INTERNAL" ? var.ecs_apps.alb_internal_listener_https_arn :
    each.value.alb_listener_https_arn,
    var.ecs_apps.alb_listener_https_arn
  )
  test_traffic_route_listener_arn           = try(
    each.value.alb_type == "EXTERNAL" ? var.ecs_apps.test_traffic_route_listener_arn :
    each.value.alb_type == "INTERNAL" ? var.ecs_apps.internal_test_traffic_route_listener_arn :
    each.value.test_traffic_route_listener_arn,
    var.ecs_apps.test_traffic_route_listener_arn
  )
}