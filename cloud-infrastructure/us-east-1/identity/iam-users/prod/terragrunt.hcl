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
      name = "prod-ecommerce-user"
      # managed_policy_arns = []
      # policy_name = "prod-ecommerce-prod"
      create_iam_access_key = false
      policy_json = {
        Version = "2012-10-17"
        Statement = [
          {
            Sid    = "SQSProdEcommerce"
            Effect = "Allow"
            Action = [
              "sqs:ReceiveMessage",
              "sqs:DeleteMessage",
              "sqs:GetQueueAttributes",
              "sqs:SendMessage"
            ]
            Resource = [
              "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:prod-ecommerce-*"
              ]
          },
          {
            Sid    = "SendEmail"
            Effect = "Allow"
            Action = [
              "ses:SendTemplatedEmail",
              "ses:SendEmail"
            ]
            Resource = [
              "arn:aws:ses:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:identity/tracking.example.com",
              "arn:aws:ses:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:template/*"
              ]
          },
          {
            Sid    = "GetS3Logo"
            Effect = "Allow"
            Action = [
              "s3:PutObject",
              "s3:DeleteObject",
              "s3:GetObject"
            ]
            Resource = [
              "arn:aws:s3:::zetrack-logo/stores-logo/*"
              ]
          },
          {
            Sid    = "InvokeProdEcommerceLambdas"
            Effect = "Allow"
            Action = [
              "lambda:InvokeFunction"
            ]
            Resource = [
              "arn:aws:lambda:us-east-1:${include.common_vars.locals.aws_account_id}:function:prod-ecommerce*"
              ]
          }
        ]
      }
    }
  ]
}