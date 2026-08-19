terraform {
  source                                = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_cluster"
}
include "root" {
  path                                  = find_in_parent_folders("root.hcl")
}

inputs = {
  ecs = [
    {
      name                              = "ecommerce-staging"
      enable                            = false
      domain_name                       = "dev.platform.example.com"
      vpc_name                          = "ecommerce-VPC"
      asg_min                           = 0
      asg_max                           = 0
      create_efs                        = true
      alb                               = true
      fargate_only                      = true
      alb_internal                      = false
      create_iam_service_linked_role    = false
      certificate_domains               = ["myapp.example.com", "tracking.example.com"]
      tags                              = {
        "Name"                            = "ecommerce-staging"
        "CostCategory"                    = "ecommerce-staging"
      }
    }
  ]
}