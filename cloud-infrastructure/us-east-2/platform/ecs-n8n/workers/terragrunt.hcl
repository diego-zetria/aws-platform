terraform {
  source                                          = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_workers"
}
include "root" {
  path                                            = find_in_parent_folders("root.hcl")
}
dependency "cloudmap" {
  config_path                                     = "${get_terragrunt_dir()}/../cloudmap"
}
inputs = {
  workers = {
    cluster_name                                  = "ecommerce-staging"
    enable_schedule                               = false
    schedule_cron_stop                            = "cron(0 2 ? * * *)"
    schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)"
    alarm_prefix                                  = "worker"
    vpc_name                                      = "ecommerce-VPC"
    service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["staging.ecommerce.internal"].private_ns_id
    tags                              = {
      "Name"                            = "ecommerce-staging"
      "CostCategory"                    = "ecommerce-staging"
    }
    apps = [
      # {
      #   name                         = "n8n-worker"
      #   image                        = "123456789012.dkr.ecr.us-east-2.amazonaws.com/n8n:1.91.1"
      #   cpu                          = 256
      #   memory                       = 512
      #   autoscaling_min              = 1
      #   autoscaling_max              = 5
      #   command                      = ["worker"]
      # },
      # {
      #   name                         = "n8n-redis"
      #   image                        = "public.ecr.aws/docker/library/redis:7.4.2"
      #   cpu                          = 256
      #   memory                       = 512
      #   autoscaling_min              = 1
      #   autoscaling_max              = 1
      #   # command                      = [""]
      # }
    ]
  }
}
