include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}
terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/s3/"
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}
inputs                                    = {
    s3                                      = [
        {
            bucket                              = "kops-config-bucket"
            control_object_ownership            = true
            object_ownership                    = "BucketOwnerPreferred"
            acl                                 = "private"
            tags                                = {
                Backup                            = false
            }
            versioning                          = {
                enabled                           = false
            }
            attach_policy                       = true
            policy                              = jsonencode({
                Version = "2012-10-17"
                Statement = [
                    {
                        Sid = "AllowPutObjectsFromAccount"
                        Effect = "Allow"
                        Principal = {
                            AWS = "arn:aws:iam::${include.common_vars.locals.aws_account_id}:root"
                        }
                        Action = [
                            "s3:*"
                        ]
                        Resource = [
                            "arn:aws:s3:::kops-config-bucket",
                            "arn:aws:s3:::kops-config-bucket/*"
                        ]
                    }
                ]
            })
        }
    ]
}