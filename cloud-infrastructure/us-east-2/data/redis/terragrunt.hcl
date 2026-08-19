terraform {
  source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/redis/"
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
# dependency "ecs_cluster" {
#   config_path                      = "../../platform/ecs_cluster"
# }
inputs = {
  redis = [
    # {
    #   name                                = "redis"
    #   environment_name                    = "prod"
    #   automatic_failover_enabled          = false
    #   at_rest_encryption_enabled          = true
    #   transit_encryption_enabled          = true
    #   multi_az_enabled                    = false
    #   engine                              = "redis"
    #   node_type                           = "cache.t3.micro"
    #   engine_version                      = "7.0"
    #   snapshot_retention_limit            = 30
    #   create_subnet_group                 = true
    #   parameter_group_name                = "default.redis7"
    #   subnet_group_name                   = "redis"
    #   subnet_ids                          = dependency.vpc.outputs.network_outputs["platform-prod"].secure_subnet_ids
    #   vpc_id                              = dependency.vpc.outputs.network_outputs["platform-prod"].vpc_id
    #   allow_security_group_ids            = [dependency.ecs_cluster.outputs.ecs_cluster_outputs["platform"].ecs_nodes_secgrp_id]
    #   # kms_key_id                          =
    #   # maintenance_window                  =
    #   # notification_topic_arn              =
    #   # number_cache_clusters               = 1
    #   # port                                = 
    #   # snapshot_window                     = 
    #   # allow_cidrs                         = []
    # }
  ]
}