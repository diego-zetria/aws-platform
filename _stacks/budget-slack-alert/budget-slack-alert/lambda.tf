resource "random_string" "random" {
  length  = 8
  special = false
  upper   = false
  numeric = false
}

# Compute a consistent hash of the Lambda package inputs
locals {
  lambda_src_hash = sha256(join("", [
    file("${path.module}/lambda/budget-to-slack.py"),
    file("${path.module}/lambda/requirements.txt")
  ]))
}

resource "aws_iam_role" "budget_slack" {
  name = "budget-slack-${random_string.random.result}"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "budget_slack" {
  name = "budget-slack-${random_string.random.result}"
  role = aws_iam_role.budget_slack.id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/budget-slack-*",
      "Effect": "Allow"
    },
    {
      "Action": [
        "ce:GetCostAndUsage"
      ],
      "Resource": "*",
      "Effect": "Allow"
    }
  ]
}
EOF
}

resource "aws_lambda_function" "budget_slack" {
  depends_on = [null_resource.build_lambda_package]
  filename         = "${path.module}/lambda/tmp/budget-to-slack.zip"
  function_name    = "budget-slack-${random_string.random.result}"
  role             = aws_iam_role.budget_slack.arn
  handler          = "budget-to-slack.lambda_handler"
  source_code_hash = local.lambda_src_hash
  timeout          = 300

  runtime = var.runtime

  environment {
    variables = {
      SLACK_WEBHOOK_URL = var.slack_webhook_url
    }
  }
}

resource "aws_cloudwatch_event_rule" "budget_slack" {
  name                = "budget-slack-${random_string.random.result}"
  description         = "Fires periodically to send AWS budget information to Slack"
  schedule_expression = var.schedule_expression
}

resource "aws_cloudwatch_event_target" "budget_slack" {
  rule      = aws_cloudwatch_event_rule.budget_slack.name
  target_id = "budget-slack-${random_string.random.result}"
  arn       = aws_lambda_function.budget_slack.arn
}

resource "aws_lambda_permission" "budget_slack" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.budget_slack.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.budget_slack.arn
}
