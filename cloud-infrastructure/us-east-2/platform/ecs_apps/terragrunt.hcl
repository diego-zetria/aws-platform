terraform {
  source                                            = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_apps"
}
include "root" {
  path                                              = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                              = find_in_parent_folders("common_vars.hcl")
  expose                                            = true
}
dependency "ecs_cluster" {
  config_path                                       = "${get_terragrunt_dir()}/../ecs-n8n/cluster"
}
dependency "vpc" {
  config_path                                       = "${get_terragrunt_dir()}/../../network/vpc"
}
inputs                                              = {
  org_name                                          = include.common_vars.locals.org_name
  name                                              = "ecs_apps"

    ecs_apps = {
      cluster_name                                  = "ecommerce-staging"

      codedeploy_role_arn                           = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].ecs_codedeploy_iam_role_arn

      # Network Setup
      vpc_id                                        = dependency.vpc.outputs.network_outputs["ecommerce"].vpc_id
      subnets                                       = dependency.vpc.outputs.network_outputs["ecommerce"].private_subnet_ids
      security_groups                               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].ecs_nodes_secgrp_id]

      # Public ALB
      alb_arn                                       = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_arn
      alb_dns_name                                  = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_dns_name
      alb_listener_https_arn                        = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_listener_https_arn
      test_traffic_route_listener_arn               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_listener_test_traffic_arn]

      # service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["staging.ecommerce.internal"].private_ns_id
      cloudmap_ns_name = "staging.ecommerce.internal"

      # Shutdown Scheduler
      enable_schedule                               = false
      schedule_cron_stop                            = "cron(0 2 ? * * *)"
      schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)" #cron(00 09 ? * MON-FRI *)

      healthcheck_path                              = "/"
      hosted_zone                                   = "myapp.example.com"
      # container_port                                = 3000

      tags                                          = {
        "Name"                                      = "ecommerce-staging"
        "CostCategory"                              = "ecommerce-staging"
      }

      apps                                          = [
      {
        name                                        = "myapp-app-beta"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-2.amazonaws.com/myapp:latest"
        hostname_create                             = true
        hostnames                                   = ["beta.myapp.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 5
        container_port                              = 3000
        alb_type                                    = "EXTERNAL"
        task_role_policies                          = [
          {
            name                                    = "allow-sm-access"
            description                             = "Allows read access to Secret Manager"
            statement                               = [
              {
                sid                                 = "AllowSMGet"
                actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
                resources                           = [
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/zetfy-app-*"
                ]
                effect                              = "Allow"
              },
              {
                sid                                 = "AllowAllAccess"
                actions                             = ["*"]
                resources                           = ["*"]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "myapp-app-prod"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-2.amazonaws.com/myapp:latest"
        hostname_create                             = true
        hostnames                                   = ["myapp.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 5
        container_port                              = 3000
        alb_type                                    = "EXTERNAL"
        task_role_policies                          = [
          {
            name                                    = "allow-sm-access"
            description                             = "Allows read access to Secret Manager"
            statement                               = [
              {
                sid                                 = "AllowSMGet"
                actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
                resources                           = [
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/zetfy-app-*"
                ]
                effect                              = "Allow"
              },
              {
                sid                                 = "AllowAllAccess"
                actions                             = ["*"]
                resources                           = ["*"]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "tracking-app-app-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-2.amazonaws.com/tracking-app-app:latest"
        hostname_create                             = true
        hostnames                                   = ["dev.tracking.example.com", "tracking.example.com"]
        hosted_zone                                 = "tracking.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 5
        container_port                              = 3000
        alb_type                                    = "EXTERNAL"
        task_role_policies                          = [
          {
            name                                    = "allow-sm-access"
            description                             = "Allows read access to Secret Manager"
            statement                               = [
              {
                sid                                 = "AllowSMGet"
                actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
                resources                           = [
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/tracking-app-app-*"
                ]
                effect                              = "Allow"
              }#,
              # {
              #   sid                                 = "AllowAllAccess"
              #   actions                             = ["*"]
              #   resources                           = ["*"]
              #   effect                              = "Allow"
              # }
            ]
          }
        ]
      }
    ]
  }
}
