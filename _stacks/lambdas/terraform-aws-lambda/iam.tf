# IAM Role for Lambda Function
resource "aws_iam_role" "lambda" {
  name               = "${var.function_name}-role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = var.tags
}

# Trust relationship policy for Lambda
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Data sources for KMS keys (with error handling)
data "aws_kms_alias" "lambda" {
  count = var.attach_policy_statements ? 1 : 0
  name  = "alias/aws/lambda"
}

# Use locals to safely handle KMS ARNs
locals {
  kms_lambda_arn = var.attach_policy_statements && length(data.aws_kms_alias.lambda) > 0 ? data.aws_kms_alias.lambda[0].target_key_arn : null
  
  # Only create the list of KMS ARNs if we have at least one valid ARN
  kms_arns = compact([
    local.kms_lambda_arn
  ])
}

# CloudWatch Logs Policy
resource "aws_iam_role_policy" "logs" {
  name   = "${var.function_name}-logs"
  role   = aws_iam_role.lambda.name
  policy = data.aws_iam_policy_document.logs.json
}

data "aws_iam_policy_document" "logs" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${var.function_name}",
      "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${var.function_name}:*"
      ]
  }
}

# VPC Policy (only if VPC configuration is provided)
resource "aws_iam_role_policy" "vpc" {
  count = var.vpc_subnet_ids != null && var.vpc_security_group_ids != null ? 1 : 0

  name   = "${var.function_name}-vpc"
  role   = aws_iam_role.lambda.name
  policy = data.aws_iam_policy.vpc[0].policy
}

data "aws_iam_policy" "vpc" {
  count = var.vpc_subnet_ids != null && var.vpc_security_group_ids != null ? 1 : 0
  arn   = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# KMS Policy for Lambda
resource "aws_iam_role_policy" "kms" {
  count = var.attach_policy_statements && length(local.kms_arns) > 0 ? 1 : 0

  name   = "${var.function_name}-kms"
  role   = aws_iam_role.lambda.name
  policy = data.aws_iam_policy_document.kms[0].json
}

data "aws_iam_policy_document" "kms" {
  count = var.attach_policy_statements && length(local.kms_arns) > 0 ? 1 : 0

  statement {
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:CreateGrant"
    ]
    resources = local.kms_arns
  }
}

# Additional custom policy statements
resource "aws_iam_role_policy" "additional_inline" {
  count = var.attach_policy_statements ? 1 : 0

  name   = "${var.function_name}-additional"
  role   = aws_iam_role.lambda.name
  policy = data.aws_iam_policy_document.additional_inline[0].json
}

data "aws_iam_policy_document" "additional_inline" {
  count = var.attach_policy_statements ? 1 : 0

  dynamic "statement" {
    for_each = var.policy_statements

    content {
      sid           = try(statement.value.sid, replace(statement.key, "/[^0-9A-Za-z]*/", ""))
      effect        = try(statement.value.effect, null)
      actions       = try(statement.value.actions, null)
      not_actions   = try(statement.value.not_actions, null)
      resources     = try(statement.value.resources, null)
      not_resources = try(statement.value.not_resources, null)

      dynamic "principals" {
        for_each = try(statement.value.principals, [])
        content {
          type        = principals.value.type
          identifiers = principals.value.identifiers
        }
      }

      dynamic "not_principals" {
        for_each = try(statement.value.not_principals, [])
        content {
          type        = not_principals.value.type
          identifiers = not_principals.value.identifiers
        }
      }

      dynamic "condition" {
        for_each = try(statement.value.condition, [])
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
} 