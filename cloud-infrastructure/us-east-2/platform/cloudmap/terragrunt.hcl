terraform {
    source                                            = "${get_parent_terragrunt_dir("root")}/../_stacks/cloudmap"
}
include "root" {
    path                                              = find_in_parent_folders("root.hcl")
}
# dependency "vpc" {
#     config_path                                       = "${get_terragrunt_dir()}/../../network/vpc"
# }
inputs = {
    cloudmap = [
        # {
        #     namespace_name                            = "internal.platform.example.com"
        #     vpc_name                                  = "platform-prod-VPC"
        #     # vpc_name                                  = dependency.vpc.outputs.network_outputs["platform-prod"].vpc_id
        #     create_private_dns_namespace              = true
        #     service_names = {}
        # }
    ]
}