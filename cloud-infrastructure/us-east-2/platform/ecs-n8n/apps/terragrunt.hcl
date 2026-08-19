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
  config_path                                       = "../cluster"
}
dependency "vpc" {
  config_path                                       = "${get_terragrunt_dir()}/../../../network/vpc"
}
dependency "cloudmap" {
  config_path                                       = "${get_terragrunt_dir()}/../cloudmap"
}

inputs                                              = {
  org_name                                          = include.common_vars.locals.org_name
  name                                              = "ecs_apps"

    ecs_apps = {
      cluster_name                                  = "ecommerce-staging"

      codedeploy_role_arn                           = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].ecs_codedeploy_iam_role_arn

      # Network Setup
      vpc_id                                        = dependency.vpc.outputs.network_outputs["ecommerce"].vpc_id
      vpc_name = "ecommerce-VPC"
      subnets                                       = dependency.vpc.outputs.network_outputs["ecommerce"].private_subnet_ids
      security_groups                               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].ecs_nodes_secgrp_id]

      # Public ALB
      alb_arn                                       = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_arn
      alb_dns_name                                  = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_dns_name
      alb_listener_https_arn                        = dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_listener_https_arn
      test_traffic_route_listener_arn               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].alb_listener_test_traffic_arn]

      service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["staging.ecommerce.internal"].private_ns_id

      # Shutdown Scheduler
      enable_schedule                               = false
      schedule_cron_stop                            = "cron(0 2 ? * * *)"
      schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)" #cron(00 09 ? * MON-FRI *)

      healthcheck_path                              = "/healthz"
      hosted_zone                                   = "dev.platform.example.com"
      container_port                                = 5678

      tags                              = {
        "Name"                            = "ecommerce-staging"
        "CostCategory"                    = "ecommerce-staging"
      }

      apps                                          = [
      # {
      #   name                                        = "n8n-editor"
      #   image                                       = "123456789012.dkr.ecr.us-east-2.amazonaws.com/n8n:1.91.1"
      #   hostname_create                             = false
      #   hostnames                                   = ["editor.dev.platform.example.com"]
      #   cpu                                         = 512
      #   memory                                      = 1024
      #   autoscaling_min                             = 0
      #   autoscaling_max                             = 0
      #   alb_type                                    = "EXTERNAL"
      #   volume_mapping                              = {
      #     "n8n-editor"                              = {
      #       id : dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].efs_fs_id
      #       root_directory : "/n8n-editor"
      #     }
      #   }
      #   efs_mapping = {
      #     "n8n-editor"                              = "/home/node/.n8n"
      #   }
      #   task_role_policies                          = [
      #     {
      #       name                                    = "allow-sm-access"
      #       description                             = "Allows read access to Secret Manager"
      #       statement                               = [
      #         {
      #           sid                                 = "AllowSMGet"
      #           actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
      #           resources                           = [
      #             "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/n8n-editor-*"
      #           ]
      #           effect                              = "Allow"
      #         }
      #       ]
      #     }
      #   ]
      # },
      # {
      #   name                                        = "n8n-webhook"
      #   image                                       = "123456789012.dkr.ecr.us-east-2.amazonaws.com/n8n:1.91.1"
      #   hostname_create                             = false
      #   hostnames                                   = ["webhook.dev.platform.example.com"]
      #   cpu                                         = 256
      #   memory                                      = 512
      #   autoscaling_min                             = 0
      #   autoscaling_max                             = 0
      #   alb_type                                    = "EXTERNAL"
      #   volume_mapping                              = {
      #     "n8n-webhook"                             = {
      #       id : dependency.ecs_cluster.outputs.ecs_cluster_outputs["ecommerce-staging"].efs_fs_id
      #       root_directory : "/n8n-webhook"
      #     }
      #   }
      #   efs_mapping                                 = {
      #     "n8n-webhook"                             = "/home/node/.n8n"
      #   }
      # }
    ]
  }
}
