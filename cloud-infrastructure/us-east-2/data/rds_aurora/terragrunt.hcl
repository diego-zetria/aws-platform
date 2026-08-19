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
    # {
    #   name                                = "n8n"
    #   db_type                             = "rds"
    #   environment_name                    = "prod"
    #   identifier                          = "n8n-rds-prod"
    #   engine                              = "postgres"
    #   engine_version                      = "15.8"
    #   family                              = "postgres15"
    #   instance_class                      = "db.t4g.micro"
    #   user                                = "master"
    #   port                                = 5432
    #   retention                           = 0
    #   allocated_storage                   = 20
    #   storage_encrypted                   = true
    #   backup                              = false
    #   multi_az                            = false
    #   apply_immediately                   = true
    #   backup_window                       = "02:00-04:00"
    #   snapshot_identifier                 = "arn:aws:rds:us-east-2:123456789012:snapshot:prod-n8n-last-snapshot"
    #   deletion_protection                 = false
    #   monitoring_interval                 = 60
    #   performance_insights_enabled        = true
    #   secret_method                       = "secretsmanager"
    #   skip_final_snapshot                 = true
    #   create_db_subnet_group              = false
    #   shutdown_schedule                   = {
    #     enabled                           = "false"
    #     cron_start                        = "0 9 ? * MON-FRI *"
    #     cron_stop                         = "0 23 ? * MON-FRI *"
    #     schedule_timezone                 = "America/Sao_Paulo"
    #   }
    #   # parameter_group_name                = n8n
    #   create_db_parameter_group           = true
    #   db_parameters                       = [
    #     {
    #       name  = "rds.force_ssl"
    #       value = "0"
    #       apply_method: "pending-reboot"
    #     }
    #   ]
    #   allow_cidrs                         = [dependency.vpc.outputs.network_outputs["ecommerce"].cidr_block]
    #   db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["ecommerce"].db_subnet_group_private_id # Using private group from ecommerce vpc
    #   db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["ecommerce"].db_subnet_group_private_id # Using private group from ecommerce vpc
    #   db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["ecommerce"].private_subnet_ids     # Using private subnets from ecommerce vpc
    #   vpc_id                              = dependency.vpc.outputs.network_outputs["ecommerce"].vpc_id
    # },
    {
      # --- Ecommerce Tracking App RDS ---
      name                                = "ecommerce"
      db_type                             = "rds"
      environment_name                    = "staging" # Assuming same environment
      # identifier                          = "ecommerce-rds-prod" # Module likely derives from name
      engine                              = "postgres"
      engine_version                      = "15.8"
      family                              = "postgres15"
      instance_class                      = "db.t4g.small" # As requested
      user                                = "master"
      port                                = 5432
      retention                           = 30
      allocated_storage                   = 20
      storage_encrypted                   = true
      backup                              = false
      multi_az                            = false
      apply_immediately                   = true
      backup_window                       = "02:00-04:00"
      # snapshot_identifier               = ""
      deletion_protection                 = false
      monitoring_interval                 = 60
      performance_insights_enabled        = true
      secret_method                       = "secretsmanager"
      skip_final_snapshot                 = true
      create_db_subnet_group              = false # Assuming subnet group exists from VPC module
      shutdown_schedule                   = { # Copied from n8n, adjust if needed
        enabled                           = "false"
        cron_start                        = "0 9 ? * MON-FRI *"
        cron_stop                         = "0 23 ? * MON-FRI *"
        schedule_timezone                 = "America/Sao_Paulo"
      }
      create_db_parameter_group           = true
      db_parameters                       = [ # Copied from n8n, adjust if needed
        {
          name  = "rds.force_ssl"
          value = "0"
          apply_method: "pending-reboot"
        }
      ]
      # --- Use ecommerce-vpc outputs --- 
      allow_cidrs                         = [dependency.vpc.outputs.network_outputs["ecommerce"].cidr_block]
      db_subnet_group_id                  = dependency.vpc.outputs.network_outputs["ecommerce"].db_subnet_group_private_id # Using private group from ecommerce vpc
      db_subnet_group_replica_id          = dependency.vpc.outputs.network_outputs["ecommerce"].db_subnet_group_private_id # Using private group from ecommerce vpc
      db_subnet_group_subnet_ids          = dependency.vpc.outputs.network_outputs["ecommerce"].private_subnet_ids     # Using private subnets from ecommerce vpc
      vpc_id                              = dependency.vpc.outputs.network_outputs["ecommerce"].vpc_id

      tags                              = {
        "Name"                            = "ecommerce-staging"
        "CostCategory"                    = "ecommerce-staging"
      }
    }
  ]
}