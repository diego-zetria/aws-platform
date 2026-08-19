resource "aws_sns_topic_subscription" "alarm_email" {
  for_each = toset(var.email)
  topic_arn = aws_sns_topic.default[0].arn
  protocol  = "email"
  endpoint  = each.value
}