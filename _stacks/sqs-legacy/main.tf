# terraform {
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = ">= 4.0"
#     }
#   }
# }

resource "aws_sqs_queue" "queue" {
  for_each = { for queue in var.queues : queue.name => queue }

  name                        = each.value.is_fifo_queue ? "${each.value.name}.fifo" : each.value.name
  fifo_queue                  = each.value.is_fifo_queue
  visibility_timeout_seconds  = each.value.visibility_timeout_seconds
  message_retention_seconds   = each.value.message_retention_seconds
  delay_seconds               = each.value.delay_seconds
  max_message_size            = each.value.max_message_size
  receive_wait_time_seconds   = each.value.receive_wait_time_seconds
  content_based_deduplication = each.value.is_fifo_queue ? each.value.content_based_deduplication : null # Only applicable for FIFO

  tags = merge(
    {
      Name = each.value.is_fifo_queue ? "${each.value.name}.fifo" : each.value.name
    },
    each.value.tags
  )
} 