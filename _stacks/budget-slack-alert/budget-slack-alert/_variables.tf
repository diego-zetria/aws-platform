variable "slack_webhook_url" {
  type        = string
  default     = ""
  description = "Slack webhook URL to send budget alerts"
}

variable "schedule_expression" {
  type        = string
  default     = "cron(0 12 ? * MON *)"
  description = "CloudWatch Event schedule expression for when to run the budget alert (default: every Monday at 9:00 AM BRT - which is 12:00 UTC)"
}

variable "runtime" {
  type        = string
  default     = "python3.10"
  description = "Runtime version of the lambda function"
}