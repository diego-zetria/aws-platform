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
  config_path                                       = "${get_terragrunt_dir()}/../../../cluster"
}
dependency "vpc" {
  config_path                                       = "${get_terragrunt_dir()}/../../../../network/vpc"
}
inputs                                              = {
    ecs_apps = {
      cluster_name                                  = "main-prod"

      codedeploy_role_arn                           = dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].ecs_codedeploy_iam_role_arn

      # Network Setup
      vpc_id                                        = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
      vpc_name                                      = "main-prod-VPC"
      subnets                                       = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
      security_groups                               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].ecs_nodes_secgrp_id]

      # Public ALB
      alb_arn                                       = dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].alb_arn
      alb_dns_name                                  = dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].alb_dns_name
      alb_listener_https_arn                        = dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].alb_listener_https_arn
      test_traffic_route_listener_arn               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].alb_listener_test_traffic_arn]

      cloudmap_ns_name                              = "ecs.internal.myapp.example.com"
      alarm_sns_topics                              = [include.common_vars.locals.sns_topic_arn]

      # Shutdown Scheduler
      enable_schedule                               = false
      schedule_cron_stop                            = "cron(0 2 ? * * *)"
      schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)" #cron(00 09 ? * MON-FRI *)

      healthcheck_path                              = "/"
      hosted_zone                                   = "myapp.example.com"
      # container_port                                = 3000

      tags                                          = {
        "CostCategory"                              = "ecommerce-staging"
      }

      apps                                          = [
      {
        name                                        = "myapp-app-prod"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-2.amazonaws.com/myapp:latest"
        hostname_create                             = true
        hostnames                                   = ["app.myapp.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 10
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/zetfy-app-prod*"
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
      # {
      #   name                                        = "myapp-back-prod"
      #   image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-1.amazonaws.com/myapp-back:latest"
      #   hostname_create                             = false
      #   hostnames                                   = ["backoffice.myapp.example.com"]
      #   cpu                                         = 512
      #   memory                                      = 1024
      #   autoscaling_min                             = 1
      #   autoscaling_max                             = 1
      #   container_port                              = 3001
      #   alb_type                                    = "EXTERNAL"
      #   task_role_policies                          = [
      #     {
      #       name                                    = "allow-sm-access"
      #       description                             = "Allows read access to Secret Manager"
      #       statement                               = [
      #         {
      #           sid                                 = "AllowSMGet"
      #           actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
      #           resources                           = [
      #             "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/myapp-back-prod*"
      #           ]
      #           effect                              = "Allow"
      #         },
      #         {
      #           sid                                 = "AllowAllAccess"
      #           actions                             = ["s3:*"]
      #           resources                           = ["*"]
      #           effect                              = "Allow"
      #         }
      #       ]
      #     }
      #   ]
      #   alb_custom_rules = [
      #     # {
      #     #     name       = "myapp-back-prod-allow-35.169.5.198"
      #     #     # paths      = ["/backoffice/*"]
      #     #     hostnames  = ["backoffice.myapp.example.com"]
      #     #     priority   = 13
      #     #     http_header = []
      #     #     source_ips = ["35.169.5.198/32"]
      #     # }
      #   ]
      # },
      {
        name                                        = "tracking-app-app-prod"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/tracking-app-app:latest"
        hostname_create                             = true
        hostnames                                   = ["tracking.example.com"]
        hosted_zone                                 = "tracking.example.com"
        cpu                                         = 256
        memory                                      = 512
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/tracking-app-app-prod*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "snacks-app-prod"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/snacks-app:latest"
        hostname_create                             = true
        hostnames                                   = ["snacks.platform.example.com"]
        hosted_zone                                 = "platform.example.com"
        cpu                                         = 256
        memory                                      = 512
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/snacks-app-prod*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      }
    ]
  }
}
