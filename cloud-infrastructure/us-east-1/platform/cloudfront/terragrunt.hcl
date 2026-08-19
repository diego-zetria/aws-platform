terraform {
    source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/cloudfront"
}
include "root" {
    path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}

inputs                                    = {
    apps                                 = [
        {
            enabled                     = false
            name                        = "tracking-app"
            description                 = "Cloudfront distribution for tracking-app"
            
            # Required variables - you'll need to replace these with actual values
            s3_bucket_id               = "tracking.example.com"  # Replace with actual S3 bucket ID
            hostnames                  = ["tracking.example.com"]  # Replace with actual hostnames
            hosted_zone               = "tracking.example.com"  # Replace with actual hosted zone
            # certificate_arn           = "arn:aws:acm:us-east-1:123456789012:certificate/your-cert-id"  # Optional: fallback if data source fails
            
            # Required for apex domain - use A record alias instead of CNAME
            hostname_alias            = true
            
            # Optional configurations (uncomment and modify as needed)
            # hostname_create           = true
            # cloudfront_forward_headers = ["*"]
            # cloudfront_logging_bucket = ""
            # cloudfront_logging_prefix = "tracking-app/"
            # minimum_protocol_version  = "TLSv1.2_2019"
            # restriction_type          = "none"
            # restriction_location      = []
            # cloudfront_web_acl_id     = ""
            # default_root_object       = "index.html"
            # wait_for_deployment       = false
            # response_page_path        = "/index.html"
            # lambda_edge               = []
            # alarms                    = {}
            # trusted_key_groups        = []
        },
        {
            enabled                     = true
            name                        = "myapp"
            description                 = "Cloudfront distribution for myapp"
            s3_bucket_id               = "myapp.example.com"
            hostnames                  = ["myapp.example.com"]
            hosted_zone               = "myapp.example.com"
            hostname_alias            = true
        }
    ]
}