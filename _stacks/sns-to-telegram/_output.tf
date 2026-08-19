output "backup_sns_topic_arns" {
    value = { for name, module in module.sns_telegram : name => module.aws_sns_topic_arn }
}