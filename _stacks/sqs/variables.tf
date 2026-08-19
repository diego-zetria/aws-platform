variable "queues" {
  description = "A list of maps, where each map represents an SQS queue to be created."
  type = any
  default = []
} 

variable "tags" {
  description = "A map of tags to add to all resources"
  type = map(string)
  default = {}
}