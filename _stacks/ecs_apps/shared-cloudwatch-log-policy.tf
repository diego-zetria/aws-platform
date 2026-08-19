# Shared CloudWatch Log Resource Policy for all ECS services
# This replaces individual policies to avoid hitting AWS account limits

resource "aws_cloudwatch_log_resource_policy" "shared_ecs_events" {
  count           = var.ecs_apps.create_shared_log_policy ? 1 : 0
  policy_document = data.aws_iam_policy_document.shared_ecs_events[0].json
  policy_name     = "capture-ecs-events-${var.ecs_apps.cluster_name}-shared"
}

data "aws_iam_policy_document" "shared_ecs_events" {
  count = var.ecs_apps.create_shared_log_policy ? 1 : 0
  statement {
    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:PutLogEventsBatch",
    ]

    # Allow access to all ECS event log groups in this cluster
    resources = ["arn:aws:logs:*:*:log-group:/ecs/events/${var.ecs_apps.cluster_name}/*:*"]

    principals {
      identifiers = ["events.amazonaws.com", "delivery.logs.amazonaws.com"]
      type        = "Service"
    }
  }
}
