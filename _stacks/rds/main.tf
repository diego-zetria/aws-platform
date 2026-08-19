module "rds_db" {
    for_each                                = { for db in try(var.dbs, []) : db.name => db if try(db.enable, false) == true }
    source                                  = "./terraform-aws-rds-0.16.1" #"git::https://github.com/DNXLabs/terraform-aws-rds.git?ref=0.15.2"
    db_type                                 = try(each.value.db_type, "rds")
    name                                    = each.value.name
    environment_name                        = try(each.value.environment_name, "dev")
    user                                    = try(each.value.user, "master")
    retention                               = each.value.retention
    instance_class                          = each.value.instance_class
    engine                                  = try(each.value.engine)
    engine_version                          = try(each.value.engine_version, "")
    port                                    = try(each.value.port, 5432)
    multi_az                                = try(each.value.multi_az, false)
    parameter_group_name                    = try(each.value.parameter_group_name, null)
    allocated_storage                       = try(each.value.allocated_storage, null)
    max_allocated_storage                   = try(each.value.max_allocated_storage, 0)
    apply_immediately                       = try(each.value.apply_immediately, true)
    snapshot_identifier                     = try(each.value.snapshot_identifier, "")
    storage_encrypted                       = each.value.storage_encrypted
    # kms_key_arn                             = try(data.aws_kms_key.rds_db[each.key].arn, "")
    backup_window                           = try(each.value.backup_window, "03:00-03:30")
    backup                                  = try(each.value.backup, false)
    secret_method                           = try(each.value.secret_method, "ssm")
    database_name                           = try(each.value.database_name, "")
    skip_final_snapshot                     = try(each.value.skip_final_snapshot, false)
    storage_type                            = try(each.value.storage_type, null)
    iops                                    = try(each.value.iops, null)
    # storage_throughput                      = try(each.value.storage_throughput, null)
    db_parameters                           = try(each.value.db_parameters, null)
    create_db_parameter_group               = try(each.value.create_db_parameter_group, false)
    create_cluster_parameter_group          = try(each.value.create_cluster_parameter_group, false)
    cluster_parameters                      = try(each.value.cluster_parameters, [])
    parameter_group_description             = try(each.value.parameter_group_description, null)
    family                                  = try(each.value.family, "")
    allow_cidrs                             = try(each.value.allow_cidrs, [])
    vpc_id                                  = try(each.value.vpc_id, [])
    db_subnet_group_id                      = try(each.value.db_subnet_group_id, "")
    db_subnet_group_replica_id              = try(each.value.db_subnet_group_replica_id, "")
    auto_minor_version_upgrade              = try(each.value.auto_minor_version_upgrade, true)
    enable_replica                          = try(each.value.enable_replica, false)
    enabled_cloudwatch_logs_exports         = try(each.value.enabled_cloudwatch_logs_exports, null)
    monitoring_interval                     = try(each.value.monitoring_interval, 60)
    identifier                              = try(each.value.identifier, "")
    allow_security_group_ids                = try(each.value.allow_security_group_ids, [])
    deletion_protection                     = try(each.value.deletion_protection, false)
    performance_insights_enabled            = try(each.value.performance_insights_enabled, false)
    iam_database_authentication_enabled     = try(each.value.iam_database_authentication_enabled, false)
    tags                                    = try(each.value.tags, {})
}

module "rds_scheduler" {
    for_each                                = { for db in try(var.dbs, []) : db.name => db if try(db.shutdown_schedule.enabled, false) }
    
    source                                  = "git::https://github.com/DNXLabs/terraform-aws-rds-scheduler.git?ref=1.2.0"
    enable                                  = each.value.shutdown_schedule.enabled
    identifier                              = module.rds_db[each.key].identifier
    cron_stop                               = each.value.shutdown_schedule.cron_stop
    cron_start                              = each.value.shutdown_schedule.cron_start
    schedule_timezone                       = each.value.shutdown_schedule.schedule_timezone
}

module "rds_monitoring" {
    for_each            = { for db in try(var.dbs, []) : "${db.name}" => db if try(db.notifications_sns_topic_arn, "") != "" }
    source              = "./terraform-aws-db-monitoring-1.4.0" #"git::https://github.com/DNXLabs/terraform-aws-db-monitoring.git?ref=1.4.0"
    identifier          = module.rds_db[each.key].identifier
    account_name        = try(each.value.account_name, "default")
    instance_class      = each.value.instance_class
    alarm_sns_topics    = try(each.value.notifications_sns_topic_arn, "")
    db_type             = try(each.value.db_type, "rds")
    high_cpu_threshold  = try(each.value.high_cpu_threshold, "80")
    # low_disk_threshold  = try(each.value.low_disk_threshold, "10")
    event_categories    = try(each.value.event_categories, "deletion,failover,failure,maintenance,low storage,notification")
}