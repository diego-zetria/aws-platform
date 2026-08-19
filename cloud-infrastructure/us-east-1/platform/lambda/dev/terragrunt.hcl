include "root" {
    path = find_in_parent_folders("root.hcl")
}

terraform {
    source = "${get_parent_terragrunt_dir("root")}/../_stacks/lambdas"
}
include "common_vars" {
    path                                    = find_in_parent_folders("common_vars.hcl")
    expose                                  = true
}
inputs = {
    tags = {
        Environment = "staging"
        CostCategory = "staging"
    }
    
    lambda_functions = [
        {
            name = "staging-ecommerce-store-integration"
            description = "Ecommerce store integration lambda function"
            handler = "staging-ecommerce-store-integration.lambda_handler"
            runtime = "python3.12"
            timeout = 60
            memory_size = 256
            source_path = "${get_terragrunt_dir()}/src/staging-ecommerce-store-integration.py"
            environment_variables = {
                SQS_QUEUE_URL = "https://sqs.us-east-1.amazonaws.com/123456789012/staging-ecommerce-store-integration"
                N8N_WEBHOOK_URL = "https://editor.dev.platform.example.com/webhook/ecommerce-sqs-workflow1"
                FRONTEND_CALLBACK_URL = "https://editor.dev.platform.example.com/webhook/032ac46f-3afa-4ff4-b729-5cda8ca41f67"
                LOG_LEVEL = "INFO"
            }            
            vpc_name = "main-prod-VPC"
            vpc_security_group_ids = ["sg-022e33fad5a668f08"]
            attach_policy_statements = true
            policy_statements = {
                sqs_access = {
                    effect = "Allow"
                    actions = [
                        "sqs:SendMessage",
                        "sqs:ReceiveMessage",
                        "sqs:DeleteMessage",
                        "sqs:GetQueueAttributes"
                    ]
                    resources = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-store-integration*"]
                }
            }
            # Lambda Permissions for triggers (allow SQS to invoke this Lambda)
            allowed_triggers = {
                sqs = {
                    service = "sqs"
                    source_arn = "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-store-integration"
                }
            }
            # Event Source Mapping (SQS trigger)
            event_source_mapping = {
                sqs_trigger = {
                    event_source_arn = "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-store-integration"
                    batch_size = 10
                    maximum_batching_window_in_seconds = 5
                    enabled = true
                }
            }
        },
        {
            name = "staging-ecommerce-register-tracking123"
            description = "Ecommerce register tracking lambda function"
            handler = "staging-ecommerce-register-tracking123.lambda_handler"
            runtime = "python3.12"
            timeout = 60
            memory_size = 256
            source_path = "${get_terragrunt_dir()}/src/staging-ecommerce-register-tracking123.py"
            environment_variables = {
                N8N_WEBHOOK_URL = "https://editor.dev.platform.example.com/webhook/ecommerce-sqs-workflow2"
                SQS_QUEUE_URL = "arn:aws:sqs:us-east-1:123456789012:staging-ecommerce-register-tracking123"
                LOG_LEVEL = "INFO"
            }

            vpc_name = "main-prod-VPC"
            vpc_security_group_ids = ["sg-022e33fad5a668f08"]
            attach_policy_statements = true
            policy_statements = {
                sqs_access = {
                    effect = "Allow"
                    actions = [
                        "sqs:SendMessage",
                        "sqs:ReceiveMessage",
                        "sqs:DeleteMessage",
                        "sqs:GetQueueAttributes"
                    ]
                    resources = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-register-tracking123*"]
                }
            }
            allowed_triggers = {
                sqs = {
                    service = "sqs"
                    source_arn = "arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-register-tracking123"
                }
            }
            
        },
        {
            name = "staging-ecommerce-emails-pipeline"
            description = "Ecommerce emails pipeline lambda function"
            handler = "staging-ecommerce-emails-pipeline.lambda_handler"
            runtime = "python3.12"
            timeout = 60
            memory_size = 256
            source_path = "${get_terragrunt_dir()}/src/staging-ecommerce-emails-pipeline.py"
            environment_variables = {
                API_BASE_URL = "https://beta.myapp.example.com"
                API_KEY     = ""  # injected at deploy time from Secrets Manager
                SQS_QUEUE_URL = "arn:aws:sqs:us-east-1:123456789012:staging-ecommerce-emails-pipeline"
                LOG_LEVEL = "INFO"
            }

            vpc_name = "main-prod-VPC"
            vpc_security_group_ids = ["sg-022e33fad5a668f08"]
            attach_policy_statements = true
            policy_statements = {
                sqs_access = {
                    effect = "Allow"
                    actions = [
                        "sqs:SendMessage",
                        "sqs:ReceiveMessage",
                        "sqs:DeleteMessage",
                        "sqs:GetQueueAttributes"
                    ]
                    resources = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-emails-pipeline*"]
                }
            }
        },
        {
            name = "staging-ecommerce-receive-transit-tracking123"
            description = "Ecommerce receive transit tracking lambda function"
            handler = "staging-ecommerce-receive-transit-tracking123.lambda_handler"
            runtime = "python3.12"
            timeout = 60
            memory_size = 256
            source_path = "${get_terragrunt_dir()}/src/staging-ecommerce-receive-transit-tracking123.py"
            environment_variables = {
                N8N_WEBHOOK_URL = "https://editor.dev.platform.example.com/webhook/ecommerce-sqs-workflow4"
                SQS_QUEUE_URL = "arn:aws:sqs:us-east-1:123456789012:staging-ecommerce-receive-transit-tracking123"
                LOG_LEVEL = "INFO"
            }

            vpc_name = "main-prod-VPC"
            vpc_security_group_ids = ["sg-022e33fad5a668f08"]
            attach_policy_statements = true
            policy_statements = {
                sqs_access = {
                    effect = "Allow"
                    actions = [
                        "sqs:SendMessage",
                        "sqs:ReceiveMessage",
                        "sqs:DeleteMessage",
                        "sqs:GetQueueAttributes"
                    ]
                    resources = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-receive-transit-tracking123*"]
                }
            }
        },
        {
            name = "staging-ecommerce-receive-delivered-tracking123"
            description = "Ecommerce receive delivered tracking lambda function"
            handler = "staging-ecommerce-receive-delivered-tracking123.lambda_handler"
            runtime = "python3.12"
            timeout = 60
            memory_size = 256
            source_path = "${get_terragrunt_dir()}/src/staging-ecommerce-receive-delivered-tracking123.py"
            environment_variables = {
                N8N_WEBHOOK_URL = "https://editor.dev.platform.example.com/webhook/ecommerce-sqs-workflow5"
                SQS_QUEUE_URL = "arn:aws:sqs:us-east-1:123456789012:staging-ecommerce-receive-delivered-tracking123"
                LOG_LEVEL = "INFO"
            }

            vpc_name = "main-prod-VPC"
            vpc_security_group_ids = ["sg-022e33fad5a668f08"]
            attach_policy_statements = true
            policy_statements = {
                sqs_access = {
                    effect = "Allow"
                    actions = [
                        "sqs:SendMessage",
                        "sqs:ReceiveMessage",
                        "sqs:DeleteMessage",
                        "sqs:GetQueueAttributes"
                    ]
                    resources = ["arn:aws:sqs:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:staging-ecommerce-receive-delivered-tracking123*"]
                }
            }
        }
    ]
} 