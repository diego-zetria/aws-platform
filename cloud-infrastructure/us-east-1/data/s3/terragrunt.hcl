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
      bucket                              = "tracking.example.com"
      control_object_ownership            = true
      object_ownership                    = "BucketOwnerPreferred"
      acl                                 = "private"
      tags                                = {
        Backup                            = false
        Purpose                           = "CloudFront Static Website"
        Application                       = "TrackingApp"
      }
      versioning                          = {
        enabled                           = false
      }
      cors_rule = [
        {
          allowed_methods = ["GET", "HEAD"]
          allowed_origins = ["https://tracking.example.com", "https://www.tracking.example.com"]
          allowed_headers = ["*"]
          expose_headers  = ["ETag"]
          max_age_seconds = 3000
        }
      ]
      attach_policy                       = true
      policy                              = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid = "AllowCloudFrontOriginAccess"
            Effect = "Allow"
            Principal = {
              Service = "cloudfront.amazonaws.com"
            }
            Action = [
              "s3:GetObject"
            ]
            Resource = [
              "arn:aws:s3:::tracking.example.com/*"
            ]
          },
          {
            Sid = "AllowAccountAdminAccess"
            Effect = "Allow"
            Principal = {
              AWS = "arn:aws:iam::${include.common_vars.locals.aws_account_id}:root"
            }
            Action = [
              "s3:*"
            ]
            Resource = [
              "arn:aws:s3:::tracking.example.com",
              "arn:aws:s3:::tracking.example.com/*"
            ]
          }
        ]
      })
    },
    {
      bucket                              = "myapp.example.com"
      control_object_ownership            = true
      object_ownership                    = "BucketOwnerPreferred"
      acl                                 = "private"
      tags                                = {
        Backup                            = false
        Purpose                           = "CloudFront Static Website"
        Application                       = "TrackingApp"
      }
      versioning                          = {
        enabled                           = false
      }
      cors_rule = [
        {
          allowed_methods = ["GET", "HEAD"]
          allowed_origins = ["https://myapp.example.com", "https://www.myapp.example.com"]
          allowed_headers = ["*"]
          expose_headers  = ["ETag"]
          max_age_seconds = 3000
        }
      ]
      attach_policy                       = true
      policy                              = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Effect = "Allow"
            Principal = {
              AWS = "arn:aws:iam::cloudfront:user/CloudFront Origin Access Identity E3C5WT4L1IJM2"
            }
            Action = "s3:GetObject"
            Resource = "arn:aws:s3:::myapp.example.com/*"
          },
          {
            Effect = "Allow"
            Principal = {
              AWS = "arn:aws:iam::cloudfront:user/CloudFront Origin Access Identity E3C5WT4L1IJM2"
            }
            Action = "s3:ListBucket"
            Resource = "arn:aws:s3:::myapp.example.com"
          },
          {
            Sid = "ForceSSLOnlyAccess"
            Effect = "Deny"
            Principal = {
              AWS = "*"
            }
            Action = "s3:*"
            Resource = [
              "arn:aws:s3:::myapp.example.com/*",
              "arn:aws:s3:::myapp.example.com"
            ]
            Condition = {
              Bool = {
                "aws:SecureTransport" = "false"
              }
            }
          }
        ]
      })
    }
  ]
} 