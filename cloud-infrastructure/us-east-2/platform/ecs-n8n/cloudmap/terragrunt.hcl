terraform {
    source                                            = "${get_parent_terragrunt_dir("root")}/../_stacks/cloudmap"
}
include "root" {
    path                                              = find_in_parent_folders("root.hcl")
}
inputs = {
    cloudmap = [
        {
            namespace_name                            = "staging.ecommerce.internal"
            vpc_name                                  = "ecommerce-VPC"
            create_private_dns_namespace              = true
            service_names = {}
            tags = {
                "Name"                            = "ecommerce-staging"
                "CostCategory"                    = "ecommerce-staging"
            }
        }
    ]
}