include "root" {
  path                                = find_in_parent_folders("root.hcl")
}

include "common_vars" {
  path                                = find_in_parent_folders("common_vars.hcl")
  expose                              = true
}
terraform {
  source                              = "${get_parent_terragrunt_dir("root")}/../_stacks//iam-user"
}

inputs = {
  users = [
    {
      name = "ecommerce-staging-sqs-n8n"
      # managed_policy_arns = []
      # policy_name = "ecommerce-staging-sqs-n8n"
      create_iam_access_key = true
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSEcommerceStaging"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = [
              "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:ecommerce-staging-troubleshooting-*",
              "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:n8n-sqs-consumers-sqs-*",
              "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:sqs-wf*",
              "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:ecommerce-tracking*"
              ]
          }
        ]
      }
    },
    {
      name = "sqs-ecommerce-wf2"
      managed_policy_arns = []
      policy_name = "sqs-n8n-workflow2"
      # use_inline_policy = true
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSWf1"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:sqs-wf2"]
          }
        ]
      }
    },
    {
      name = "sqs-ecommerce-wf3"
      managed_policy_arns = []
      policy_name = "sqs-n8n-workflow3"
      # use_inline_policy = true
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSWf1"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:sqs-wf3"]
          }
        ]
      }
    },
    {
      name = "sqs-ecommerce-wf4"
      managed_policy_arns = []
      policy_name = "sqs-n8n-workflow4"
      # use_inline_policy = true
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSWf1"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:sqs-wf4"]
          }
        ]
      }
    },
    {
      name = "sqs-ecommerce-wf5"
      managed_policy_arns = []
      policy_name = "sqs-n8n-workflow5"
      # use_inline_policy = true
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSWf1"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:sqs-wf5"]
          }
        ]
      }
    },
  ]
}