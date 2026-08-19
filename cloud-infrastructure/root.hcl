locals {
  # Default to us-east-1 if not overridden
  aws_region = try(read_terragrunt_config(find_in_parent_folders("common_vars.hcl")).locals.aws_region, "us-east-2")
}

# Generate an AWS provider block
generate "provider" {
  path      = "_provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"

  default_tags {
    tags = { CreatedBy = "Terraform" }
  }
}
EOF
}

remote_state {
  backend = "s3"
  generate = {
    path      = "_backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket                = "tf-state-backend"
    key                   = "${path_relative_to_include()}/terraform.tfstate"
    region                = "us-east-2"
    encrypt               = true
    disable_bucket_update = true
    # assume_role = {
    #   role_arn = "arn:aws:iam::123456789012:role/TerraformBackendAccess"
    # }
  }
}