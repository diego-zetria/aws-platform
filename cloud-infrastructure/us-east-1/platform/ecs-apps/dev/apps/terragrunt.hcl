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

      # Use shared CloudWatch log resource policy to avoid account limits
      create_shared_log_policy                      = true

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
        name                                        = "myapp-app-beta"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/myapp:latest"
        hostname_create                             = true
        hostnames                                   = ["beta.myapp.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/zetfy-app-beta*"
                ]
                effect                              = "Allow"
              },
              {
                sid                                 = "AllowAllAccess"
                actions                             = ["s3:*"]
                resources                           = ["*"]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "myapp-back-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/myapp-back:latest"
        hostname_create                             = false
        hostnames                                   = ["backoffice-beta.myapp.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 0
        autoscaling_max                             = 0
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/myapp-back-dev*"
                ]
                effect                              = "Allow"
              },
              {
                sid                                 = "AllowAllAccess"
                actions                             = ["s3:*"]
                resources                           = ["*"]
                effect                              = "Allow"
              }
            ]
          }
        ]
        alb_custom_rules = [
          {
            name       = "myapp-back-dev"
              paths      = ["/backoffice/*"]
              hostnames  = ["beta.myapp.example.com"]
              priority   = 3
              http_header = []
              source_ips = []
            }
          ]
      },
      {
        name                                        = "tracking-app-app-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/tracking-app-app:latest"
        hostname_create                             = true
        hostnames                                   = ["dev.tracking.example.com"]
        hosted_zone                                 = "tracking.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 3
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/tracking-app-app-dev*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "snacks-backoffice-front-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/snacks-backoffice-front:latest"
        hostname_create                             = true
        hostnames                                   = ["snacks-backoffice.dev.app-client.example.com"]
        hosted_zone                                 = "dev.app-client.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/snacks-backoffice-front-dev*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "snacks-backoffice-back-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/snacks-backoffice-back:latest"
        hostname_create                             = true
        hostnames                                   = ["snacks-backoffice-api.dev.app-client.example.com"]
        hosted_zone                                 = "dev.app-client.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/snacks-backoffice-back-dev*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "snacks-app-front-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/snacks-app-front:latest"
        hostname_create                             = true
        hostnames                                   = ["snacks.dev.app-client.example.com"]
        hosted_zone                                 = "dev.app-client.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/snacks-app-front-dev*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "snacks-app-back-dev"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.${include.common_vars.locals.aws_region}.amazonaws.com/snacks-app-back:latest"
        hostname_create                             = true
        hostnames                                   = ["snacks-api.dev.app-client.example.com"]
        hosted_zone                                 = "dev.app-client.example.com"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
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
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/snacks-app-back-dev*"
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
