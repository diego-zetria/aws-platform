resource "aws_iam_role" "default" {
  count = var.telegram_bot_token == "" ? 0 : 1

  name_prefix = "telegram-lambda"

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

resource "aws_iam_policy" "default" {
  count = var.telegram_bot_token == "" ? 0 : 1

  name_prefix = "cloudwatchfull-lambda"
  path        = "/"
  description = "IAM policy for a lambda function"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:CreateLogGroup",
        "cloudwatch:*"
      ],
      "Resource": [
        "arn:aws:logs:*:*:*",
        "arn:aws:cloudwatch:*:*:*"
      ],
      "Effect": "Allow"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  count = var.telegram_bot_token == "" ? 0 : 1

  role       = aws_iam_role.default[0].name
  policy_arn = aws_iam_policy.default[0].arn
}

resource "random_string" "lambda_suffix" {
  length  = 8
  special = false
  lower   = true
  numeric = false
}

# Compute a consistent hash of the Lambda package inputs
locals {
  lambda_src_hash = sha256(join("", [
    file("${path.module}/lambda/telegram-sns.py")
  ]))
}

resource "aws_lambda_function" "default" {
  count = var.telegram_bot_token == "" ? 0 : 1

  depends_on = [null_resource.build_lambda_package]
  filename         = "${path.module}/lambda/tmp/sns-telegram.zip"
  function_name    = "telegram-cloudwatch-notification-${var.sns_topic_name != "" ? var.sns_topic_name : random_string.lambda_suffix.result}"
  role             = aws_iam_role.default[0].arn
  handler          = "telegram-sns.lambda_handler"
  timeout          = 30
  source_code_hash = local.lambda_src_hash

  runtime = "python3.10"

  environment {
    variables = {
      TELEGRAM_BOT_TOKEN = var.telegram_bot_token
      TELEGRAM_CHAT_ID   = var.telegram_chat_id
    }
  }
}

resource "aws_lambda_permission" "with_sns" {
  count = var.telegram_bot_token == "" ? 0 : 1

  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.default[0].function_name
  principal     = "sns.amazonaws.com"
  source_arn    = var.sns_topic_arn != "" ? var.sns_topic_arn : aws_sns_topic.default[0].arn
}

resource "aws_sns_topic_subscription" "lambda_subscription" {
  count = var.telegram_bot_token == "" ? 0 : 1

  #topic_arn = data.aws_sns_topic.health_topic_client.arn
  #endpoint  = data.aws_lambda_function.slack-lambda-function.arn
  topic_arn  = var.sns_topic_arn != "" ? var.sns_topic_arn : aws_sns_topic.default[0].arn
  protocol   = "lambda"
  endpoint   = aws_lambda_function.default[0].arn
  depends_on = [aws_lambda_function.default]
}
