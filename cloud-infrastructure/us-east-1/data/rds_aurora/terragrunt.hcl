terraform {
  source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/rds/"
}
include "root" {
  path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                    = find_in_parent_folders("common_vars.hcl")
  expose                                  = true
}
dependency "vpc" {
  config_path                             = "${get_terragrunt_dir()}/../../network/vpc"
}
inputs = {
    dbs = [
        {
            enable                              = true
            name                                = "staging-ecommerce"
            db_type                             = "rds"
            environment_name                    = "staging"
            identifier                          = "staging-ecommerce"
            engine                              = "postgres"
            family                              = "postgres15"
            engine_version                      = "15.12"
            instance_class                      = "db.t4g.small"

            # Storage Setup
            port                                = 5432
            allocated_storage                   = 20
            # max_allocated_storage               = 100
            storage_encrypted                   = true

            backup                              = false
            retention                           = 1
            backup_window                       = "02:00-04:00"
            multi_az                            = false
            apply_immediately                   = true
            deletion_protection                 = false
            monitoring_interval                 = 60
            performance_insights_enabled        = true
            secret_method                       = "secretsmanager"
            skip_final_snapshot                 = true
            snapshot_identifier                 = "arn:aws:rds:us-east-1:123456789012:snapshot:staging-ecommerce"
            shutdown_schedule                   = {
                enabled                           = "false"
                cron_start                        = "0 9 ? * MON-FRI *"
                cron_stop                         = "0 23 ? * MON-FRI *"
                schedule_timezone                 = "America/Sao_Paulo"
            }

            # Parameter Group Setup
            create_db_parameter_group           = true
            parameter_group_name                = "staging-ecommerce-pg15"
            parameter_group_description         = "Custom parameter group for RDS staging-ecommerce PostgreSQL"
            family                              = "postgres15"
            db_parameters                       = [
                {
                    name  = "track_activity_query_size"
                    value = "8192"
                    apply_method = "pending-reboot"
                },
                {
                    name  = "rds.force_ssl"
                    value = "0"
                    apply_method = "pending-reboot"
                }
            ]

            # Notifications Setup
            notifications_sns_topic_arn         = include.common_vars.locals.sns_topic_arn
            account_name                        = "${include.common_vars.locals.aws_account_name}-staging"
            event_categories                    = "deletion,failover,failure,maintenance,low storage"

            # Network Setup
            allow_cidrs                         = [dependency.vpc.outputs.network_outputs["main-prod"].cidr_block]
            db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
            vpc_id                              = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
            tags = {
                CostCategory = "staging"
            }
        },
        # {
        #     enable                              = true
        #     name                                = "prod-ecommerce"
        #     db_type                             = "aurora"
        #     environment_name                    = "prod"
        #     identifier                          = "prod-ecommerce"
        #     engine                              = "aurora-postgresql"
        #     family                              = "aurora-postgresql15"
        #     engine_version                      = "15.12"
        #     instance_class                      = "db.t4g.medium"

        #     # Storage Setup
        #     port                                = 5432
        #     allocated_storage                   = 20
        #     max_allocated_storage               = 100
        #     storage_encrypted                   = true

        #     backup                              = true
        #     retention                           = 1
        #     backup_window                       = "02:00-04:00"
        #     multi_az                            = false
        #     apply_immediately                   = true
        #     deletion_protection                 = true
        #     monitoring_interval                 = 60
        #     performance_insights_enabled        = true
        #     secret_method                       = "secretsmanager"
        #     skip_final_snapshot                 = true
        #     # snapshot_identifier                 = ""
        #     shutdown_schedule                   = {
        #         enabled                           = "false"
        #         cron_start                        = "0 9 ? * MON-FRI *"
        #         cron_stop                         = "0 23 ? * MON-FRI *"
        #         schedule_timezone                 = "America/Sao_Paulo"
        #     }

        #     # Parameter Group Setup
        #     create_cluster_parameter_group      = true
        #     parameter_group_name                = "prod-ecommerce-pg15"
        #     parameter_group_description         = "Custom parameter group for RDS prod-ecommerce PostgreSQL"
        #     cluster_parameters                       = [
        #         {
        #             name  = "track_activity_query_size"
        #             value = "8192"
        #             apply_method = "pending-reboot"
        #         },
        #         {
        #             name  = "rds.force_ssl"
        #             value = "0"
        #             apply_method = "pending-reboot"
        #         }
        #     ]

        #     # Notifications Setup
        #     notifications_sns_topic_arn         = include.common_vars.locals.sns_topic_arn
        #     account_name                        = "${include.common_vars.locals.aws_account_name}-prod"
        #     event_categories                    = "deletion,failover,failure,maintenance,low storage"

        #     # Network Setup
        #     allow_cidrs                         = [dependency.vpc.outputs.network_outputs["main-prod"].cidr_block]
        #     db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
        #     db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
        #     db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
        #     vpc_id                              = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
        #     tags = {
        #         CostCategory = "prod-ecommerce"
        #     }
        # },
        {
            enable                              = true
            name                                = "prod-ecommerce-v2"
            db_type                             = "aurora"
            environment_name                    = "prod"
            identifier                          = "prod-ecommerce-v2"
            engine                              = "aurora-postgresql"
            family                              = "aurora-postgresql15"
            engine_version                      = "15.12"
            instance_class                      = "db.t4g.medium"

            # Storage Setup
            port                                = 5432
            allocated_storage                   = 20
            max_allocated_storage               = 100
            storage_encrypted                   = true

            backup                              = true
            retention                           = 7
            backup_window                       = "02:00-04:00"
            multi_az                            = false
            apply_immediately                   = true
            deletion_protection                 = true
            monitoring_interval                 = 60
            performance_insights_enabled        = true
            secret_method                       = "secretsmanager"
            skip_final_snapshot                 = true
            snapshot_identifier                 = "arn:aws:rds:us-east-1:123456789012:cluster-snapshot:prod-ecommerce-2025-06-27"
            shutdown_schedule                   = {
                enabled                           = "false"
                cron_start                        = "0 9 ? * MON-FRI *"
                cron_stop                         = "0 23 ? * MON-FRI *"
                schedule_timezone                 = "America/Sao_Paulo"
            }

            # Parameter Group Setup
            create_cluster_parameter_group      = true
            parameter_group_name                = "prod-ecommerce-v2-pg15"
            parameter_group_description         = "Custom parameter group for RDS prod-ecommerce PostgreSQL v2"
            cluster_parameters                       = [
                {
                    name  = "track_activity_query_size"
                    value = "8192"
                    apply_method = "pending-reboot"
                },
                {
                    name  = "rds.force_ssl"
                    value = "0"
                    apply_method = "pending-reboot"
                }
            ]

            # Notifications Setup
            notifications_sns_topic_arn         = include.common_vars.locals.sns_topic_arn
            account_name                        = "${include.common_vars.locals.aws_account_name}-prod"
            event_categories                    = "deletion,failover,failure,maintenance,low storage"

            # Network Setup
            allow_cidrs                         = [dependency.vpc.outputs.network_outputs["main-prod"].cidr_block]
            db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
            vpc_id                              = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
            tags = {
                CostCategory = "prod-ecommerce"
            }
        },
        {
            enable                              = true
            name                                = "prod-ecommerce-v3"
            db_type                             = "aurora"
            environment_name                    = "prod"
            identifier                          = "prod-ecommerce-v3"
            engine                              = "aurora-postgresql"
            family                              = "aurora-postgresql15"
            engine_version                      = "15.12"
            instance_class                      = "db.t4g.medium"

            # Storage Setup
            port                                = 5432
            allocated_storage                   = 20
            max_allocated_storage               = 100
            storage_encrypted                   = true

            backup                              = true
            retention                           = 7
            backup_window                       = "02:00-04:00"
            multi_az                            = false
            apply_immediately                   = true
            deletion_protection                 = true
            monitoring_interval                 = 60
            performance_insights_enabled        = true
            secret_method                       = "secretsmanager"
            skip_final_snapshot                 = true
            snapshot_identifier                 = "arn:aws:rds:us-east-1:123456789012:cluster-snapshot:rds:prod-ecommerce-v2-2025-08-22-07-13"
            shutdown_schedule                   = {
                enabled                           = "false"
                cron_start                        = "0 9 ? * MON-FRI *"
                cron_stop                         = "0 23 ? * MON-FRI *"
                schedule_timezone                 = "America/Sao_Paulo"
            }

            # Parameter Group Setup
            create_cluster_parameter_group      = true
            parameter_group_name                = "prod-ecommerce-v3-pg15"
            parameter_group_description         = "Custom parameter group for RDS prod-ecommerce PostgreSQL v3"
            cluster_parameters                       = [
                {
                    name  = "track_activity_query_size"
                    value = "8192"
                    apply_method = "pending-reboot"
                },
                {
                    name  = "rds.force_ssl"
                    value = "0"
                    apply_method = "pending-reboot"
                }
            ]

            # Notifications Setup
            notifications_sns_topic_arn         = include.common_vars.locals.sns_topic_arn
            account_name                        = "${include.common_vars.locals.aws_account_name}-prod"
            event_categories                    = "deletion,failover,failure,maintenance,low storage"

            # Network Setup
            allow_cidrs                         = [dependency.vpc.outputs.network_outputs["main-prod"].cidr_block]
            db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["main-prod"].db_subnet_group_private_id
            db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
            vpc_id                              = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
            tags = {
                CostCategory = "prod-ecommerce"
            }
        }
    ]
}