module "lambda" {
    source  = "./terraform-aws-lambda"

    for_each                                            = { for lambda in var.lambda_functions : lambda.name => lambda }

    # Required variables
    function_name = each.value.name
    handler       = try(each.value.handler, "lambda_function.lambda_handler")
    runtime       = try(each.value.runtime, "python3.12")
    source_path   = each.value.source_path

    # Optional variables with defaults
    description                       = try(each.value.description, "")
    timeout                          = try(each.value.timeout, 60)
    memory_size                      = try(each.value.memory_size, 256)
    environment_variables            = try(each.value.environment_variables, {})
    cloudwatch_logs_retention_in_days = try(each.value.cloudwatch_logs_retention_in_days, 60)

    # VPC Configuration
    vpc_subnet_ids         = try(data.aws_subnets.private.ids, each.value.vpc_subnet_ids, null)
    vpc_security_group_ids = try(each.value.vpc_security_group_ids, null)

    # IAM Policy Configuration
    attach_policy_statements = try(each.value.attach_policy_statements, false)
    policy_statements        = try(each.value.policy_statements, {})

    # Lambda Permissions for triggers
    allowed_triggers = try(each.value.allowed_triggers, {})

    # Event Source Mapping
    event_source_mapping = try(each.value.event_source_mapping, {})

    # Tags
    tags = merge(var.tags, try(each.value.tags, {}))
}