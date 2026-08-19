# AWS Lambda Terraform Module

This is a simplified AWS Lambda Terraform module that creates Lambda functions with the essential features you need.

## Features

- ✅ **Lambda Function Creation** - Creates AWS Lambda functions with configurable runtime, memory, timeout
- ✅ **Environment Variables** - Supports environment variables for your Lambda functions
- ✅ **VPC Integration** - Optional VPC placement with subnet and security group configuration
- ✅ **IAM Policies** - Automatic IAM role creation with custom policy statements
- ✅ **Lambda Permissions** - Resource-based policies to allow other AWS services to invoke your functions
- ✅ **Event Source Mapping** - Configure triggers from SQS, EventBridge, and other event sources
- ✅ **CloudWatch Logs** - Automatic log group creation with configurable retention (default: 60 days)
- ✅ **For Each Support** - Use `for_each` with `try()` functions for flexible configurations
- ✅ **Default Values** - Sensible defaults for common configurations

## Usage

### Basic Lambda Function

```hcl
lambda_functions = [
  {
    name = "my-lambda-function"
    source_path = "${get_terragrunt_dir()}/src/my-function.py"
    handler = "lambda_function.lambda_handler"
    runtime = "python3.12"
    environment_variables = {
      ENVIRONMENT = "staging"
      LOG_LEVEL = "INFO"
    }
  }
]
```

### Lambda with VPC Configuration

```hcl
lambda_functions = [
  {
    name = "vpc-lambda-function"
    source_path = "${get_terragrunt_dir()}/src/my-function.py"
    vpc_subnet_ids = ["subnet-12345", "subnet-67890"]
    vpc_security_group_ids = ["sg-12345"]
  }
]
```

### Lambda with Custom IAM Policies

```hcl
lambda_functions = [
  {
    name = "lambda-with-permissions"
    source_path = "${get_terragrunt_dir()}/src/my-function.py"
    attach_policy_statements = true
    policy_statements = {
      s3_access = {
        effect = "Allow"
        actions = ["s3:GetObject", "s3:PutObject"]
        resources = ["arn:aws:s3:::my-bucket/*"]
      }
      sqs_access = {
        effect = "Allow"
        actions = [
          "sqs:SendMessage",
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage"
        ]
        resources = ["arn:aws:sqs:*:*:*"]
      }
    }
  }
]
```

### Lambda with SQS Trigger

```hcl
lambda_functions = [
  {
    name = "sqs-triggered-lambda"
    source_path = "${get_terragrunt_dir()}/src/my-function.py"
    
    # Allow SQS to invoke this Lambda
    allowed_triggers = {
      sqs = {
        service = "sqs"
        source_arn = "arn:aws:sqs:us-east-1:123456789012:my-queue"
      }
    }
    
    # Create event source mapping
    event_source_mapping = {
      sqs_trigger = {
        event_source_arn = "arn:aws:sqs:us-east-1:123456789012:my-queue"
        batch_size = 10
        maximum_batching_window_in_seconds = 5
        enabled = true
      }
    }
  }
]
```

### Lambda with EventBridge Trigger

```hcl
lambda_functions = [
  {
    name = "eventbridge-lambda"
    source_path = "${get_terragrunt_dir()}/src/my-function.py"
    
    allowed_triggers = {
      eventbridge = {
        service = "events"
        source_arn = "arn:aws:events:us-east-1:123456789012:rule/my-rule"
      }
    }
  }
]
```

## Variables

### Required Variables

| Name | Description | Type |
|------|-------------|------|
| `name` | Unique name for your Lambda Function | `string` |
| `source_path` | Path to your Lambda source code file | `string` |

### Optional Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `description` | Description of your Lambda Function | `string` | `""` |
| `handler` | Lambda Function entrypoint | `string` | `"lambda_function.lambda_handler"` |
| `runtime` | Lambda Function runtime | `string` | `"python3.12"` |
| `timeout` | Function timeout in seconds | `number` | `60` |
| `memory_size` | Memory allocation in MB | `number` | `256` |
| `environment_variables` | Environment variables map | `map(string)` | `{}` |
| `cloudwatch_logs_retention_in_days` | Log retention period | `number` | `60` |
| `vpc_subnet_ids` | VPC subnet IDs | `list(string)` | `null` |
| `vpc_security_group_ids` | VPC security group IDs | `list(string)` | `null` |
| `attach_policy_statements` | Whether to attach custom policies | `bool` | `false` |
| `policy_statements` | Custom IAM policy statements | `map(any)` | `{}` |
| `allowed_triggers` | Service permissions to invoke Lambda | `map(any)` | `{}` |
| `event_source_mapping` | Event source configurations | `map(any)` | `{}` |
| `tags` | Resource tags | `map(string)` | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `lambda_functions` | Map of all created Lambda functions with their details |
| `lambda_function_arns` | List of Lambda function ARNs |
| `lambda_function_names` | List of Lambda function names |

## Module Structure

The module automatically creates:

1. **Lambda Function** - The core function resource
2. **IAM Role** - Execution role with appropriate permissions
3. **CloudWatch Log Group** - For function logs with 60-day retention
4. **IAM Policies** - CloudWatch logs, VPC (if needed), and custom policies
5. **Lambda Permissions** - Resource-based policies for triggers
6. **Event Source Mappings** - For SQS, EventBridge, and other event sources

## Examples

See the `terragrunt.hcl` file for complete examples showing:
- Basic Lambda functions
- VPC configuration
- SQS triggers
- EventBridge triggers
- Custom IAM policies
- Multiple functions in one configuration 