# IAM Roles Terraform Module

This module creates AWS IAM roles with support for managed policies, inline policies, and custom trust relationships. It's designed to work with Terragrunt.

## Module Structure

```
modules/
└── iam-roles/
    └── main.tf  # Contains the module implementation
```

## How to Use

### 1. Module Input Variables

The module accepts a map of role configurations through the `roles` variable. Each role can have:

- `name` - (Required) Name of the IAM role
- `description` - (Optional) Description of the role
- `managed_policy_arns` - (Optional) List of AWS managed policy ARNs to attach
- `inline_policies` - (Optional) Map of inline policy documents
- `max_session_duration` - (Optional) Maximum session duration in seconds (default: 3600)
- `tags` - (Optional) Resource tags
- `assume_role_policy` - (Required) Trust relationship policy document

### 2. Create New Roles

To create additional roles, add new entries to the `roles` map in your terragrunt.hcl file:

```hcl
# Add a new role to the inputs.roles map
lambda_execution_role = {
  name                = "lambda-execution-role"
  description         = "Execution role for Lambda functions"
  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"]
  inline_policies = {
    "dynamodb_access" = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["dynamodb:GetItem", "dynamodb:PutItem"]
          Resource = "arn:aws:dynamodb:*:*:table/my-table"
        }
      ]
    })
  }
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
  tags = {
    Environment = "prod"
    ManagedBy   = "terragrunt"
  }
}
```

### 3. Customizing Trust Relationships

For roles with different trust relationships, you can create additional local variables in your terragrunt.hcl:

```hcl
locals {
  # CircleCI OIDC trust policy (already implemented)
  circleci_trust_policy = jsonencode({...})
  
  # AWS service trust policy example
  lambda_trust_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}
```

## Outputs

The module provides the following outputs:

- `role_arns` - Map of role keys to their ARNs
- `role_names` - Map of role keys to their names

## Example Usage with Multiple Teams

```hcl
# terragrunt.hcl for team-specific roles

locals {
  # Common values
  circleci_oidc_provider = "arn:aws:iam::111111111111:oidc-provider/oidc.circleci.com/org/1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb"
  circleci_audience      = "1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb"
  
  # Team-specific conditions
  team_conditions = {
    devops = {
      condition = {
        StringEquals = {
          "oidc.circleci.com/org/1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb:aud" = local.circleci_audience
          "oidc.circleci.com/org/1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb:sub" = "org/devops-team"
        }
      }
    }
    developers = {
      condition = {
        StringEquals = {
          "oidc.circleci.com/org/1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb:aud" = local.circleci_audience
          "oidc.circleci.com/org/1a19dea5-9f8a-48cb-8b2b-d285c5ea6fcb:sub" = "org/dev-team"
        }
      }
    }
  }
  
  # Generate trust policies for each team
  team_trust_policies = {
    for team, config in local.team_conditions : team => jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Principal = {
            Federated = local.circleci_oidc_provider
          }
          Action = "sts:AssumeRoleWithWebIdentity"
          Condition = config.condition
        }
      ]
    })
  }
}

inputs = {
  roles = {
    # DevOps team role
    devops_admin = {
      name                = "circleci-devops-admin"
      description         = "Admin role for DevOps team"
      managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
      assume_role_policy  = local.team_trust_policies.devops
      tags = {
        Team = "DevOps"
      }
    }
    
    # Developer team role
    developer_role = {
      name                = "circleci-developer"
      description         = "Developer role with limited permissions"
      managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
      inline_policies = {
        "s3_deployments" = jsonencode({
          Version = "2012-10-17"
          Statement = [
            {
              Effect   = "Allow"
              Action   = ["s3:PutObject"]
              Resource = "arn:aws:s3:::dev-deployments/*"
            }
          ]
        })
      }
      assume_role_policy = local.team_trust_policies.developers
      tags = {
        Team = "Developers"
      }
    }
  }
}
```