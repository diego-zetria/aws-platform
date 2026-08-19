terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/ses"
}
include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}

inputs                                      = {
    ses      = [
        {
            domain = "tracking.example.com"
        },
        {
            domain = "app-client.example.com"
        }
    ]
}