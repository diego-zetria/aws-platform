terraform {
  source                                = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_cluster"
}
include "root" {
  path                                  = find_in_parent_folders("root.hcl")
}
# dependency "vpc" {
#   config_path                            = "${get_terragrunt_dir()}/../../network/vpc"
# }
# dependency "acm" {
#   config_path                            = "${get_terragrunt_dir()}/../../network/acm"
# }

inputs = {
  ecs = [
    {
      name                              = "platform"
      enable                            = false
      # certificate_arn                   = dependency.acm.outputs.certificate_arns["0"]
      domain_name                       = "platform.example.com"
      asg_min                           = 0
      asg_max                           = 0
      create_efs                        = true
      alb                               = false
      fargate_only                      = true
      alb_internal                      = false
      create_iam_service_linked_role    = true
      vpc_name                          = "platform-prod-VPC"
      certificate_domains               = ["tracking.example.com", "myapp.example.com"]
      # private_subnet_ids                = dependency.vpc.outputs.network_outputs["platform-prod"].private_subnet_ids
      # public_subnet_ids                 = dependency.vpc.outputs.network_outputs["platform-prod"].public_subnet_ids
      # secure_subnet_ids                 = dependency.vpc.outputs.network_outputs["platform-prod"].secure_subnet_ids
      # vpc_id                            = dependency.vpc.outputs.network_outputs["platform-prod"].vpc_id
      # vpn_cidr                          = dependency.vpc.outputs.network_outputs["platform-prod"].cidr_block
    }
  ]
}