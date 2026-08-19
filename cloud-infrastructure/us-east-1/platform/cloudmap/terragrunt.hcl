terraform {
    source                                            = "${get_parent_terragrunt_dir("root")}/../_stacks/cloudmap"
}
include "root" {
    path                                              = find_in_parent_folders("root.hcl")
}
inputs = {
    cloudmap = [
        {
            namespace_name                            = "ecs.internal.myapp.example.com"
            vpc_name                                  = "main-prod-VPC"
            create_private_dns_namespace              = true
            service_names = {}
            tags = {
                "Name"                            = "main-prod"
                "CostCategory"                    = "main-prod"
            }
        }
    ]
}