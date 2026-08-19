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
# dependency "ecs_cluster" {
#   config_path                           = "../ecs_cluster"
# }
inputs                                  = {
  org_name                              = include.common_vars.locals.org_name
  name                                  = "ec2"

  ec2                                   = {
    alb                                 = false
    alb_name                            = "myorg-prod"
    vpc_id                              = dependency.vpc.outputs.network_outputs["ecommerce"].vpc_id
    # cidr_blocks                         = [dependency.vpc.outputs.network_outputs["ecommerce"].cidr_block]
    subnet_id                           = dependency.vpc.outputs.network_outputs["ecommerce"].private_subnet_ids
    hosted_zone                         = "platform.example.com"
    vms                                 = [
      # {
      #   name                            = "vpn-pritunl"
      #   environment_name                = "prod"
      #   aws_account_name                = "myorg"
      #   ami_id                          = "ami-0c3b809fcf2445b6a"
      #   instance_name                   = "vpn-pritunl"
      #   instance_type                   = "t3.micro"
      #   volume_size                     = 100
      #   hostnames                       = ["vpn.myorg.ai", "vpn.platform.example.com"]
      #   ingress_ports_tcp               = [22, 80, 443, 1194]
      #   cidr_blocks                     = ["0.0.0.0/0"]
      #   subnet_id                       = dependency.vpc.outputs.network_outputs["ecommerce"].public_subnet_ids
      #   create_eip                      = true
      #   userdata                        = <<EOT
      #     sudo dnf update -y && sudo dnf install -y nc gcc postgresql15.x86_64 \
      #     && sudo dnf install -y vim docker && systemctl start docker && systemctl enable  docker
      #   EOT
      #   custom_roles                    = {
      #     enabled                       = true
      #     managed_policies              = ["arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore", "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"]
      #     policies                      = []
      #   }
      # },
      # {
      #   name                            = "n8n-observability"
      #   environment_name                = "prod"
      #   aws_account_name                = "myorg"
      #   ami_id                          = "ami-060a84cbcb5c14844"
      #   instance_name                   = "n8n-observability"
      #   instance_type                   = "c6a.large"
      #   volume_size                     = 50
      #   hostnames                       = ["grafana.platform.example.com"]
      #   ingress_ports_tcp               = [22, 80, 443, 3000, 5678]
      #   cidr_blocks                     = ["0.0.0.0/0"]
      #   subnet_id                       = dependency.vpc.outputs.network_outputs["ecommerce"].public_subnet_ids
      #   create_eip                      = true
      #   userdata                        = <<EOT
      #     sudo dnf update -y && sudo dnf install -y nc gcc postgresql15.x86_64 \
      #     && sudo dnf install -y vim docker && systemctl start docker && systemctl enable docker \
      #     && sudo curl -L https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m) -o /usr/local/bin/docker-compose \
      #     &&  sudo chmod +x /usr/local/bin/docker-compose \
      #     && docker-compose version
      #   EOT
      #   tags                            = {
      #     Backup                        = "weekly"
      #   }
      #   custom_roles                    = {
      #     enabled                       = true
      #     managed_policies              = [
      #       "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
      #       "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
      #       "arn:aws:iam::aws:policy/AmazonEC2FullAccess",
      #       "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess",
      #       "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser",
      #       "arn:aws:iam::aws:policy/CloudWatchFullAccess",
      #       "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess"
      #     ]
      #     policies                      = [
      #       {
      #         name       = "AllowReadingTagsInstancesRegionsFromEC2"
      #         effect    = "Allow"
      #         actions   = ["ec2:DescribeTags", "ec2:DescribeInstances", "ec2:DescribeRegions"]
      #         resources = ["*"]
      #       },
      #       {
      #         name       = "AllowReadingResourcesForTags"
      #         effect    = "Allow"
      #         actions   = ["tag:GetResources"]
      #         resources = ["*"]
      #       },
      #       {
      #         name       = "AllowAssumeGrafanaReadOnlyRole"
      #         effect    = "Allow"
      #         actions   = ["sts:AssumeRole"]
      #         resources = ["*"]
      #       },
      #       {
      #         name       = "SNSPublish"
      #         effect    = "Allow"
      #         actions   = ["sns:Publish"]
      #         resources = ["*"]
      #       }
      #     ]
      #   }
      # }
    ]
  }
}