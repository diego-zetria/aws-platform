variable "sqs_queues" {
  description = "A map of SQS queue objects containing details like ARN. Should come from the SQS module outputs."
  type        = map(object({ arn = string, id = string, name = string }))
  default     = {}
}

variable "user_sets" {
  description = "A list of objects, each defining a set of producer/consumer users for a specific queue."
  type = list(object({
    queue_key          = string # The key used in the sqs_queues map (e.g., the queue name input)
    producer_user_name = string
    consumer_user_name = string
    tags               = optional(map(string), {})
  }))
  default = []
} 