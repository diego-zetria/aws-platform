include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "sqs" {
  config_path = "../../platform/sqs" # Path to the SQS terragrunt directory

  # Optional: Configure Terragrunt to automatically retry errors during dependency fetching
  # mock_outputs_allowed_terraform_commands = ["plan", "apply"]
  # mock_outputs = {
  #   queues = {
  #     "tracking-app-activation-queue" = { arn = "mock-arn", id = "mock-id", name = "mock-name" }
  #   }
  # }
}

terraform {
  source = "${get_parent_terragrunt_dir("root")}/../_stacks/iam-sqs-users"
}

inputs = {
  # Pass the full map of queue details from the dependency
  sqs_queues = dependency.sqs.outputs.queues

  # Define the list of user sets to create
  user_sets = [
    {
      queue_key          = "ecommerce-tracking-app-activation-queue" # Must match the key in sqs_queues map (which comes from the 'name' input in sqs terragrunt)
      producer_user_name = "ecommerce-portal-sqs-producer" # Original producer
      consumer_user_name = "ecommerce-n8n-sqs-consumer"    # Original consumer
      # tags = { Queue = "activation" }
    },
    {
      queue_key          = "ecommerce-tracking-app-missing-tracking-queue" # Must match the key in sqs_queues map
      producer_user_name = "ecommerce-missing-tracking-producer" # New producer
      consumer_user_name = "ecommerce-missing-tracking-consumer" # New consumer
      # tags = { Queue = "missing-tracking" }
    }
  ]
} 