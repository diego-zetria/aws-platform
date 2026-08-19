terraform {
  source                                          = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_workers"
}
include "root" {
  path                                            = find_in_parent_folders("root.hcl")
}
inputs = {
  workers = {
    cluster_name                                  = "main-prod"
    enable_schedule                               = false
    schedule_cron_stop                            = "cron(0 2 ? * * *)"
    schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)"
    alarm_prefix                                  = "worker"
    vpc_name                                      = "main-prod-VPC"
    # service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["ecs.internal.myapp.example.com"].private_ns_id
    cloudmap_ns_name                              = "ecs.internal.myapp.example.com"
    tags                              = {
      "Name"                            = "ecommerce-staging"
      "CostCategory"                    = "ecommerce-staging"
    }
    apps = [
      {
        name                         = "n8n-worker-dev"
        image                        = "123456789012.dkr.ecr.us-east-2.amazonaws.com/n8n:1.98.0"
        cpu                          = 256
        memory                       = 512
        autoscaling_min              = 0
        autoscaling_max              = 0
        command                      = ["worker"]
      },
      {
        name                         = "n8n-redis-dev"
        image                        = "123456789012.dkr.ecr.us-east-1.amazonaws.com/redis:7.4.4"
        cpu                          = 256
        memory                       = 512
        autoscaling_min              = 0
        autoscaling_max              = 0
        # command                      = [""]
      }
    ]
  }
}
