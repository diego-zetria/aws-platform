terraform {
  source                                          = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_workers"
}
include "root" {
  path                                            = find_in_parent_folders("root.hcl")
}
dependency "ecs_cluster" {
  config_path                                     = "../ecs_cluster"
}
# dependency "vpc" {
#   config_path                                     = "${get_terragrunt_dir()}/../../network/vpc"
# }
# dependency "cloudmap" {
#   config_path                                     = "${get_terragrunt_dir()}/../cloudmap"
# }
inputs = {
  workers = {
    cluster_name                                  = "platform"
    enable_schedule                               = false
    schedule_cron_stop                            = "cron(0 2 ? * * *)"
    schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)"
    alarm_prefix                                  = "worker"
    vpc_name                                      = "platform-prod-VPC"
    # vpc_id                                        = dependency.vpc.outputs.network_outputs["platform-prod"].vpc_id
    # security_groups                               = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["platform"].ecs_nodes_secgrp_id]
    # subnets                                       = dependency.vpc.outputs.network_outputs["platform-prod"].private_subnet_ids
    # service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["internal.platform.example.com"].private_ns_id
    # apps                                          = yamldecode(file(("inputs.yaml")))
    apps                                          = [
      
    ]
  }
}
