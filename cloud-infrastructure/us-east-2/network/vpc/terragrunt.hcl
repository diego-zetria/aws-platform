include "root" {
  path                              = find_in_parent_folders("root.hcl")
}

terraform {
  source                            = "${get_parent_terragrunt_dir("root")}../../_stacks/vpc"
}

inputs = {
  vpc = [
    {
      name                            = "platform-prod"
      vpc_cidr                        = "10.1.0.0/16"
      enabled                         = false
      newbits                         = 8
      nat                             = false
      multi_nat                       = false
      create_dbsubgroup_private       = true
      create_dbsubgroup_public        = false
      create_dbsubgroup_secure        = true
      public_nacl_icmp                = false
      public_nacl_inbound_tcp_ports   = ["80","443","22","1194"]
      max_az                          = 2
      vpc_endpoint_dynamodb_gateway   = false
      vpc_endpoint_s3_gateway         = false
      vpc_flow_logs                   = false
    },
    {
      name                            = "ecommerce"
      vpc_cidr                        = "10.2.0.0/16"
      enabled                         = false
      newbits                         = 8
      nat                             = false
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