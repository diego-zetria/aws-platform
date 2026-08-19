variable "queues" {
  description = "A list of maps, where each map represents an SQS queue to be created."
  type = list(object({
    name                          = string
    is_fifo_queue                 = optional(bool, false)
    visibility_timeout_seconds    = optional(number, 30)
    message_retention_seconds     = optional(number, 345600) # 4 days
    delay_seconds                 = optional(number, 0)
    max_message_size              = optional(number, 262144) # 256 KiB
    receive_wait_time_seconds     = optional(number, 0) # Short polling
    content_based_deduplication   = optional(bool, false) # Only relevant for FIFO
    # Add other common SQS parameters as needed, e.g., redrive_policy
    tags                          = optional(map(string), {})
  }))
  default = []
} 