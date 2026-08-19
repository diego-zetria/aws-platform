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
    name = "n8n-ses"
    managed_policy_arns = []
    policy_json = jsonencode({
        "Version": "2012-10-17",
        "Statement": [
        {
            "Sid": "N8nSES",
            "Effect": "Allow",
            "Action": [
                "ses:SendEmail",
                "ses:SendRawEmail",
                "ses:SendTemplatedEmail",
                "ses:SendBulkTemplatedEmail",
                "ses:SendEmailPermissions",
                "ses:SendEmail"
            ],
            "Resource": ["*"]
            # "Resource": ["arn:aws:ses:us-east-2:123456789012:identity/platform.example.com"]
        }
        ]
    })
}