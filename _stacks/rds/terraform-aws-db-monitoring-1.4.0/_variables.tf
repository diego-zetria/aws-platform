variable "identifier" {
  default     = ""
  description = "RDS database instance identifier"
}

variable "instance_class" {
  description = "RDS database instance class"
}

variable "alarm_sns_topics" {
  default     = ""
  description = "Alarm topics to create and alert on RDS instance metrics"
}

variable "account_name" {
  default     = ""
  description = "Name of the AWS account to identify the alarms"
}

variable "event_categories" {
  default     = "availability,deletion,failover,failure,low storage,maintenance,notification,read replica,recovery,restoration"
  description = "A list of event categories for a SourceType that you want to subscribe to. See https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_Events.Messages.html"
}

variable "db_type" {
  default     = "rds"
  description = "Type of the DB: rds or aurora"
  type        = string
}

variable "high_cpu_threshold" {
  default     = "80"
  description = "High CPU threshold"
}

# variable "low_disk_threshold" {
#   default     = "10"
#   description = "Low disk threshold"
# }