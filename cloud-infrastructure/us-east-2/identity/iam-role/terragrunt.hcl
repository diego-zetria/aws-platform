terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/iam-roles"
}
include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}
inputs = {
    roles = {
        GithubActionsDeployRole = {
            name                = "GitHubActionsDeployRole"
            description         = "Administrator role for Github Actions pipelines"
            managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
            assume_role_policy  = jsonencode({
                Version = "2012-10-17"
                Statement = [
                {
                    Effect = "Allow"
                    Principal = {
                        Federated = "arn:aws:iam::${include.common_vars.locals.aws_account_id}:oidc-provider/token.actions.githubusercontent.com"
                    }
                    Action = "sts:AssumeRoleWithWebIdentity"
                    Condition = {
                        StringEquals = {
                            "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
                        }
                        StringLike = {
                            "token.actions.githubusercontent.com:sub": "repo:${include.common_vars.locals.github_organization}/*"
                        }
                    }
                }
                ]
            })
            max_session_duration = 3600
            tags = {
                Environment = "all"
                ManagedBy   = "terragrunt"
                Purpose     = "Github Actions Deployment"
            }
        }
    }
} 