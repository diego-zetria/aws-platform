include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "${get_parent_terragrunt_dir("root")}/../_stacks/sqs"
}

inputs = {
  tags = {
    Environment = "staging"
    CostCategory = "staging"
  }
  
  queues = [
    {
      name                        = "staging-ecommerce-store-integration" # sqs-wf1
      visibility_timeout_seconds  = 120
      create_dlq                  = true
      dlq_name                    = "staging-ecommerce-store-integration-dlq"
      message_retention_seconds   = 1209600  # 14 days (default)
      receive_wait_time_seconds   = 10       # Short polling (default)
    },
    {
      name                        = "staging-ecommerce-register-tracking123" # sqs-wf2
      visibility_timeout_seconds  = 120
      create_dlq                  = true
      dlq_name                    = "staging-ecommerce-register-tracking123-dlq"
      message_retention_seconds   = 1209600  # 14 days (default)
      receive_wait_time_seconds   = 10       # Short polling (default)
    },
    {
      name                        = "staging-ecommerce-emails-pipeline" # sqs-wf3
      visibility_timeout_seconds  = 120
      create_dlq                  = true
      dlq_name                    = "staging-ecommerce-emails-pipeline-dlq"
      message_retention_seconds   = 1209600  # 14 days (default)
      receive_wait_time_seconds   = 10       # Short polling (default)
    },
    {
      name                        = "staging-ecommerce-receive-transit-tracking123" # sqs-wf4
      visibility_timeout_seconds  = 120
      create_dlq                  = true
      dlq_name                    = "staging-ecommerce-receive-transit-tracking123-dlq"
      message_retention_seconds   = 1209600  # 14 days (default)
      receive_wait_time_seconds   = 10       # Short polling (default)
    },
    {
      name                        = "staging-ecommerce-receive-delivered-tracking123" # sqs-wf5 
      visibility_timeout_seconds  = 120
      create_dlq                  = true
      dlq_name                    = "staging-ecommerce-receive-delivered-tracking123-dlq"
      message_retention_seconds   = 1209600  # 14 days (default)
      receive_wait_time_seconds   = 10       # Short polling (default)
    }
  ]
} 