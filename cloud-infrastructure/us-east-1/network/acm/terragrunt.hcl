include "root" {
  path                              = find_in_parent_folders("root.hcl")
}

terraform {
  source                            = "${get_parent_terragrunt_dir("root")}../../_stacks/acm"
}

dependency "hosted_zone" {
  config_path = "../hosted_zones"
}

inputs = {
    certificates = [
        {
          domain_names             = ["tracking.example.com", "*.tracking.example.com"] #dependency.hosted_zone.outputs.acm_domain_names_by_zone["tracking.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        },
        {
          domain_names             = ["myapp.example.com", "*.myapp.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        },
        {
          domain_names             = ["platform.example.com", "*.platform.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        },
        {
          domain_names             = ["dev.platform.example.com", "*.dev.platform.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        },
        {
          domain_names             = ["app-client.example.com", "*.app-client.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        },
        {
          domain_names             = ["dev.app-client.example.com", "*.dev.app-client.example.com"]
          validation_method        = "DNS"
          create_validation_record = true
        }
    ]
}