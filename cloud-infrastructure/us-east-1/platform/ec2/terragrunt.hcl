terraform {
  source                                = "${get_parent_terragrunt_dir("root")}/../_stacks/ec2"
}
include "root" {
  path                                  = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                  = find_in_parent_folders("common_vars.hcl")
  expose                                = true
}
dependency "vpc" {
  config_path                           = "${get_terragrunt_dir()}/../../network/vpc"
}
inputs                                  = {
  org_name                              = include.common_vars.locals.org_name
  name                                  = "ec2"

  ec2                                   = {
    alb                                 = false
    alb_name                            = "main-prod"
    vpc_id                              = dependency.vpc.outputs.network_outputs["main-prod"].vpc_id
    # cidr_blocks                         = [dependency.vpc.outputs.network_outputs["main-prod"].cidr_block]
    subnet_id                           = dependency.vpc.outputs.network_outputs["main-prod"].private_subnet_ids
    hosted_zone                         = "myapp.example.com"
    vms                                 = [
      {
        name                            = "vpn-main-prod-us-east-1"
        environment_name                = "prod"
        ami_id                          = "ami-0f2f41a545dbbb41f"
        instance_name                   = "vpn-pritunl"
        instance_type                   = "t3.micro"
        volume_size                     = 30
        hostnames                       = ["vpn.myapp.example.com"] # vpn.platform.example.com
        ingress_ports_tcp               = [22, 80, 443, 1194, 1195]
        cidr_blocks                     = ["0.0.0.0/0"]
        subnet_id                       = dependency.vpc.outputs.network_outputs["main-prod"].public_subnet_ids
        create_eip                      = true
        # userdata                        = <<EOT
        #   sudo dnf update -y && sudo dnf install -y nc gcc postgresql15.x86_64 \
        #   && sudo dnf install -y vim docker && systemctl start docker && systemctl enable  docker
        # EOT
        custom_roles                    = {
          enabled                       = true
          managed_policies              = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore", "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"]
          policies                      = [
            {
              name       = "EC2FullAccess"
              effect    = "Allow"
              actions   = ["*"]
              resources = ["*"]
            }
          ]
        }
      },
      {
        name                            = "tmp"
        environment_name                = "prod"
        ami_id                          = "ami-09e6f87a47903347c"
        instance_name                   = "tmp"
        instance_type                   = "t3.micro"
        volume_size                     = 30
        ingress_ports_tcp               = [22, 80, 443, 1194]
        cidr_blocks                     = ["0.0.0.0/0"]
        create_eip                      = false
        userdata                        = <<EOT
          sudo dnf update -y && sudo dnf install -y nc gcc postgresql15.x86_64 \
          && sudo dnf install -y vim docker && systemctl start docker && systemctl enable  docker
        EOT
        custom_roles                    = {
          enabled                       = true
          managed_policies              = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore", "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"]
          policies                      = [
            {
              name       = "EC2FullAccess"
              effect    = "Allow"
              actions   = ["*"]
              resources = ["*"]
            }
          ]
        }
      }
    ]
  }
}