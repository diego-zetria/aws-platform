include "root" {
  path                              = find_in_parent_folders("root.hcl")
}

terraform {
  source                            = "${get_parent_terragrunt_dir("root")}../../_stacks/acm"
}

dependency "hosted_zone" {
  config_path = "../hosted_zone"
}

inputs = {
    certificates = [
        # {
        #   domain_names             = dependency.hosted_zone.outputs.acm_domain_names_by_zone["platform.example.com"]
        #   validation_method        = "DNS"
        #   create_validation_record = true
        # },
        # {
        #   domain_names             = dependency.hosted_zone.outputs.acm_domain_names_by_zone["dev.platform.example.com"]
        #   validation_method        = "DNS"
        #   create_validation_record = true
        # },
        # {
        #   domain_names             = dependency.hosted_zone.outputs.acm_domain_names_by_zone["myapp.example.com"]
        #   validation_method        = "DNS"
        #   create_validation_record = true
        # },
        # {
        #   domain_names             = dependency.hosted_zone.outputs.acm_domain_names_by_zone["tracking.example.com"]
        #   validation_method        = "DNS"
        #   create_validation_record = true
        # }
    ]
}