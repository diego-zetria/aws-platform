# terraform-aws-sns-telegram

[![Lint Status](https://github.com/DNXLabs/terraform-aws-sns/workflows/Lint/badge.svg)](https://github.com/DNXLabs/terraform-aws-sns/actions)
[![LICENSE](https://img.shields.io/github/license/DNXLabs/terraform-aws-sns)](https://github.com/DNXLabs/terraform-aws-sns/blob/master/LICENSE)

This is a module that creates an AWS SNS Application Module for Telegram notifications and it was designed to be used with `DNXLabs/terraform-aws-monitoring`.

The following resources will be created:
 
 - Simple Notification Services (SNS) topic
 - Provides a Lambda Function resource. Lambda allows you to trigger execution of code in response to events in AWS, enabling serverless backend solutions. The Lambda function parses AWS events and sends them to Telegram via Bot API.
 - Gives an external source (like a CloudWatch Event Rule, SNS, or S3) permission to access the Lambda function. In our case is SNS
 - An SNS topic policy resource

## Usage

### Setting up Telegram Bot

1. Create a new Telegram bot by messaging [@BotFather](https://t.me/botfather)
2. Send `/newbot` command and follow the instructions
3. Copy the bot token provided by BotFather
4. Add the bot to your desired chat/channel
5. Get your chat ID by:
   - For private chat: Send a message to your bot, then visit `https://api.telegram.org/bot<YOUR_BOT_TOKEN>/getUpdates` and look for the `chat.id` value
   - For group/channel: Add the bot to the group, send a message mentioning the bot, then visit the same URL
6. Use the bot token and chat ID in the module configuration

### Supported AWS Event Types

The Lambda function can parse and format the following AWS event types:
- AWS Backup notifications
- AWS Budget alerts
- CloudWatch Alarms
- ALB/ELB CloudWatch Alarms
- RDS Event Notifications

<!--- BEGIN_TF_DOCS --->

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 0.12.0 |

## Providers

| Name | Version |
|------|---------|
| aws | n/a |
| random | n/a |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| account\_ids | List of accounts to allow publishing to SNS (optional - only when SNS topic is created) | `list(string)` | `[]` | no |
| email | Email address to subscribe notification to (optional) | `list(string)` | `[]` | no |
| telegram\_bot\_token | Telegram Bot Token for sending notifications (optional) | `string` | `""` | no |
| telegram\_chat\_id | Telegram Chat ID where notifications will be sent (optional) | `string` | `""` | no |
| sns\_kms\_encryption | Enabled KMS CMK encryption at rest for SNS Topic | `bool` | `false` | no |
| sns\_topic\_arn | SNS Topic to use instead of creating one (optional) | `string` | `""` | no |
| sns\_topic\_name | Topic name (optional - creates SNS topic) | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| aws\_sns\_topic\_arn | n/a |

<!--- END_TF_DOCS --->

## Authors

Juam Sousa
## License

Apache 2 Licensed. See [LICENSE](https://github.com/DNXLabs/terraform-aws-sns/blob/master/LICENSE) for full details.
