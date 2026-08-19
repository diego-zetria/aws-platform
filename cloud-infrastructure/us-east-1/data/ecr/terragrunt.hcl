terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks//ecr"
}

include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}

include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}
inputs = {
    org_name                                = include.common_vars.locals.org_name
    name                                    = "ecr"

    ecr = {
        scan_type                           = "BASIC"
        scan_frequency                      = "MANUAL"
        lifecycle_policy                    = jsonencode({
            rules = [
                {
                    rulePriority = 1,
                    description  = "Keep only the last 10 images",
                    selection = {
                        tagStatus     = "any",
                        countType     = "imageCountMoreThan",
                        countNumber   = 10
                    },
                    action = {
                        type = "expire"
                    }
                }
            ]
        })
        trust_account_ids                   = ["${include.common_vars.locals.aws_account_id}"]
        repositories                        = [
            { name                              = "n8n" },
            { name                              = "myapp"},
            { name                              = "tracking-app-app"},
            { name                              = "redis"},
            { name                              = "myapp-back"},
            { name                              = "snacks-app"},
            { name                              = "snacks-backoffice-front"},
            { name                              = "snacks-backoffice-back"},
            { name                              = "snacks-app-front"},
            { name                              = "snacks-app-back"}
        ]
    }
}