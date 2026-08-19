# output "queues" {
#   description = "Map of queue objects created, keyed by name."
#   value = {
#     for k, queue in aws_sqs_queue.queue : k => {
#       arn = queue.arn
#       id  = queue.id # This is the queue URL
#       name = queue.name
#     }
#   }
# } 