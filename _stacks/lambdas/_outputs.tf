output "lambda_functions" {
  description = "Map of created Lambda functions"
  value = {
    for name, lambda in module.lambda : name => {
      arn                   = lambda.lambda_function_arn
      function_name         = lambda.lambda_function_name
      invoke_arn           = lambda.lambda_function_invoke_arn
      role_arn             = lambda.lambda_role_arn
      role_name            = lambda.lambda_role_name
      log_group_name       = lambda.cloudwatch_log_group_name
      log_group_arn        = lambda.cloudwatch_log_group_arn
    }
  }
}

output "lambda_function_arns" {
  description = "List of Lambda function ARNs"
  value       = [for lambda in module.lambda : lambda.lambda_function_arn]
}

output "lambda_function_names" {
  description = "List of Lambda function names"
  value       = [for lambda in module.lambda : lambda.lambda_function_name]
}
