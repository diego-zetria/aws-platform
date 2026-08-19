# output "backup_sns_topic_arns" {
#   value = { for name, module in module.backup_notifications : name => module.aws_sns_topic_arn }
# }