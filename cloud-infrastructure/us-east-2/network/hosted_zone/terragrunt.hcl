include "root" {
  path                              = find_in_parent_folders("root.hcl")
}
terraform {
  source                            = "${get_parent_terragrunt_dir("root")}../../_stacks/hosted_zone"
}

inputs = {
    zone = [
        {route53_domain              = "platform.example.com"},
        {route53_domain              = "dev.platform.example.com"},
        {route53_domain              = "myapp.example.com"},
        {route53_domain              = "tracking.example.com"}
    ]
}
