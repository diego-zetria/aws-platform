terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/openid_connect_provider"
}
include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}

inputs                                      = {
    org_name                                = include.common_vars.locals.org_name
    name                                    = "openid_connect_provider"
    openid_connect_provider                 = [
        {
            name                            = "GithubActions"
            url                             = "https://token.actions.githubusercontent.com"
            client_id_list                  = ["sts.amazonaws.com"]
            thumbprint_list                 = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
            tags                            = {
                "Name"                      = "GithubActions"
            }
        }
    ]
}