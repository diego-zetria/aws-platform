module "ecs_workers" {
    for_each                        = { for worker in var.workers.apps : worker.name => worker }
    source                          = "./terraform-aws-ecs-app-worker-2.7.0" #"git::https://github.com/DNXLabs/terraform-aws-ecs-app-worker.git?ref=2.7.0"
    name                            = try(each.value.name)
    image                           = try(each.value.image, "nginx:latest")
    alarm_prefix                    = try(each.value.alarm_prefix, var.workers.alarm_prefix)
    cluster_name                    = try(each.value.cluster_name, var.workers.cluster_name)
    desired_count                   = try(each.value.desired_count, 1)
    cpu                             = try(each.value.cpu, 256)
    memory                          = try(each.value.memory, 512)
    autoscaling_cpu                 = try(each.value.autoscaling_cpu, true)
    autoscaling_max                 = try(each.value.autoscaling_max, 3)
    autoscaling_memory              = try(each.value.autoscaling_memory, true)
    autoscaling_min                 = try(each.value.autoscaling_min, 0)
    autoscaling_target_cpu          = try(each.value.autoscaling_target_cpu, 80)
    autoscaling_target_memory       = try(each.value.autoscaling_target_memory, 80)
    autoscaling_scale_in_cooldown   = try(each.value.autoscaling_scale_in_cooldown, 30)
    without_capacity_provider       = try(each.value.without_capacity_provider, false)
    launch_type                     = try(each.value.launch_type, "FARGATE")
    fargate_spot                    = try(each.value.fargate_spot, true)
    network_mode                    = try(each.value.launch_type, "EC2") == "FARGATE" ? "awsvpc" : null
    task_role_policies              = try(each.value.custom_roles, [])
    static_variables                = try(each.value.static_variables, var.workers.static_variables, {})
    service_discovery_ns            = try(length(data.aws_service_discovery_dns_namespace.selected) > 0 ? data.aws_service_discovery_dns_namespace.selected[0].id : "", var.workers.service_discovery_ns, "")
    command                         = try(each.value.command, null)
    tags                            = try(var.workers.tags, each.value.tags, {})

    vpc_id                          = try(data.aws_vpc.selected.id, var.workers.vpc_id)
    security_groups                 = try(var.workers.security_groups, data.aws_security_groups.selected.ids)
    subnets                         = try(
        length(each.value.subnets) > 0 ? each.value.subnets : var.workers.subnets,
        data.aws_subnets.private.ids
    )
}