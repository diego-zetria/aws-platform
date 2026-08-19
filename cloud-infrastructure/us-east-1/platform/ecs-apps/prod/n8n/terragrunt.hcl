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
  org_name                                          = include.common_vars.locals.org_name
  name                                              = "ecs_apps"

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

      # service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["staging.ecommerce.internal"].private_ns_id
      cloudmap_ns_name                              = "ecs.internal.myapp.example.com"
      alarm_sns_topics                              = [include.common_vars.locals.sns_topic_arn]

      # Shutdown Scheduler
      enable_schedule                               = false
      schedule_cron_stop                            = "cron(0 2 ? * * *)"
      schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)" #cron(00 09 ? * MON-FRI *)

      healthcheck_path                              = "/healthz"
      hosted_zone                                   = "platform.example.com"
      container_port                                = 5678

      tags                                          = {
        "CostCategory"                              = "n8n-prod"
      }

      apps                                          = [
      {
        name                                        = "n8n-editor-prod"
        image                                       = "123456789012.dkr.ecr.us-east-1.amazonaws.com/n8n:1.98.0"
        hostname_create                             = true
        hostnames                                   = ["editor.platform.example.com"]
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 5
        alb_type                                    = "EXTERNAL"
        volume_mapping                              = {
          "n8n-editor-prod"                              = {
            id : dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].efs_fs_id
            root_directory : "/n8n-editor-prod"
          }
        }
        efs_mapping = {
          "n8n-editor-prod"                              = "/home/node/.n8n"
        }
        task_role_policies                          = [
          {
            name                                    = "allow-sm-access"
            description                             = "Allows read access to Secret Manager"
            statement                               = [
              {
                sid                                 = "AllowSMGet"
                actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
                resources                           = [
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/n8n-editor-prod*"
                ]
                effect                              = "Allow"
              }
            ]
          }
        ]
      },
      {
        name                                        = "n8n-webhook-prod"
        image                                       = "123456789012.dkr.ecr.us-east-1.amazonaws.com/n8n:1.98.0"
        hostname_create                             = true
        hostnames                                   = ["webhook.platform.example.com"]
        cpu                                         = 256
        memory                                      = 512
        autoscaling_min                             = 1
        autoscaling_max                             = 5
        alb_type                                    = "EXTERNAL"
        volume_mapping                              = {
          "n8n-webhook-prod"                             = {
            id : dependency.ecs_cluster.outputs.ecs_cluster_outputs["main-prod"].efs_fs_id
            root_directory : "/n8n-webhook-prod"
          }
        }
        efs_mapping                                 = {
          "n8n-webhook-prod"                             = "/home/node/.n8n"
        }
      }
    ]
  }
}
