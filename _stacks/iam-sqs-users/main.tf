terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
}

locals {
  # Create a map keyed by user name for easier iteration
  users_to_create = flatten([
    for set in var.user_sets : [
      {
        type               = "producer"
        user_name          = set.producer_user_name
        queue_key          = set.queue_key
        queue_arn          = var.sqs_queues[set.queue_key].arn
        policy_name_suffix = "-SQSSendMessagePolicy"
        policy_description = "Allow sending messages to ${set.queue_key} SQS queue"
        policy_actions     = ["sqs:SendMessage"]
        tags               = set.tags
      },
      {
        type               = "consumer"
        user_name          = set.consumer_user_name
        queue_key          = set.queue_key
        queue_arn          = var.sqs_queues[set.queue_key].arn
        policy_name_suffix = "-SQSConsumePolicy"
        policy_description = "Allow consuming messages from ${set.queue_key} SQS queue"
        policy_actions     = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
        tags               = set.tags
      }
    ]
  ])
  users_map = { for user in local.users_to_create : user.user_name => user }
}

# --- IAM Users ---
resource "aws_iam_user" "user" {
  for_each = local.users_map

  name = each.value.user_name
  path = "/sqs/"
  tags = each.value.tags
}

# --- IAM Policies ---
resource "aws_iam_policy" "policy" {
  for_each = local.users_map

  name        = "${each.value.user_name}${each.value.policy_name_suffix}"
  path        = "/sqs/"
  description = each.value.policy_description

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = each.value.policy_actions
        Effect   = "Allow"
        Resource = each.value.queue_arn
      },
    ]
  })
  tags = each.value.tags
}

# --- Policy Attachments ---
resource "aws_iam_user_policy_attachment" "attach" {
  for_each = local.users_map

  user       = aws_iam_user.user[each.key].name
  policy_arn = aws_iam_policy.policy[each.key].arn
} 