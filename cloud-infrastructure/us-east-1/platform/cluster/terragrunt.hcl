terraform {
  source                                = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_cluster"
}
include "root" {
  path                                  = find_in_parent_folders("root.hcl")
}

inputs = {
  ecs = [
    {
      name                              = "main-prod"
      enable                            = true
      domain_name                       = "myapp.example.com"
      vpc_name                          = "main-prod-VPC"
      asg_min                           = 0
      asg_max                           = 0
      create_efs                        = true
      alb                               = true
      fargate_only                      = true
      alb_internal                      = false
      create_iam_service_linked_role    = false
      certificate_domains               = ["myapp.example.com", "tracking.example.com", "dev.platform.example.com", "platform.example.com", "app-client.example.com", "dev.app-client.example.com"]
      tags                              = {
        "Name"                            = "main-prod"
        "CostCategory"                    = "main-prod"
      }
    }
  ]
}