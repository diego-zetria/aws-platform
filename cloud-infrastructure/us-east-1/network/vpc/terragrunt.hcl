include "root" {
  path                              = find_in_parent_folders("root.hcl")
}

terraform {
  source                            = "${get_parent_terragrunt_dir("root")}../../_stacks/vpc"
}

inputs = {
  vpc = [
    {
      name                            = "main-prod"
      vpc_cidr                        = "10.10.0.0/16"
      enabled                         = true
      newbits                         = 8
      nat                             = true # TODO: change to true
      multi_nat                       = false
      create_dbsubgroup_private       = true
      create_dbsubgroup_public        = false
      create_dbsubgroup_secure        = false
      public_nacl_icmp                = false
      public_nacl_inbound_tcp_ports   = ["22", "80","443", "1194"]
      max_az                          = 2
      vpc_endpoint_dynamodb_gateway   = false
      vpc_endpoint_s3_gateway         = false
      vpc_flow_logs                   = false
    }
  ]
}