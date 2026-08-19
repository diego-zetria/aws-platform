

module "cache_redis" {
    source                           = "git::https://github.com/DNXLabs/terraform-aws-redis.git?ref=0.2.1"
    for_each                         = { for redis in var.redis : redis.name => redis }
    name                             = "redis-${each.value.environment_name}"
    environment_name                 = each.value.environment_name
    automatic_failover_enabled       = try(each.value.automatic_failover_enabled, false)
    at_rest_encryption_enabled       = try(each.value.at_rest_encryption_enabled, false)
    transit_encryption_enabled       = try(each.value.transit_encryption_enabled, false)
    multi_az_enabled                 = try(each.value.multi_az_enabled, false)
    engine                           = try(each.value.engine, "redis")
    engine_version                   = each.value.engine_version
    # kms_key_id                       = try(each.value.at_rest_encryption_enabled, false ) ? aws_kms_key.redis_key.arn : ""
    maintenance_window               = try(each.value.maintenance_window, "sun:05:00-sun:07:00")
    node_type                        = try(each.value.node_type, "cache.t2.micro")
    notification_topic_arn           = try(each.value.notification_topic_arn, "")
    port                             = try(each.value.port, 6379)
    snapshot_retention_limit         = try(each.value.snapshot_retention_limit, 0)
    snapshot_window                  = try(each.value.snapshot_window, "03:00-04:00")
    parameter_group_name             = try(each.value.parameter_group_name)
    create_subnet_group              = try(each.value.create_subnet_group, true)
    subnet_group_name                = "${each.value.environment_name}-cachesubnet"
    allow_security_group_ids         = try(each.value.allow_security_group_ids, [])
    allow_cidrs                      = try(each.value.allow_cidrs, [])
    subnet_ids                       = try(each.value.subnet_ids)
    vpc_id                           = try(each.value.vpc_id)
}

# resource "aws_kms_key" "redis_key" {}

# resource "aws_kms_alias" "redis_alias" {
#     name          = "alias/redis"
#     # name          = "alias/redis-${local.workspace.environment_name}"
#     target_key_id = aws_kms_key.redis_key.key_id
# }