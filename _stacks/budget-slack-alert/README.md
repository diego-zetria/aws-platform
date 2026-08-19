# AWS Budget Slack Alert

This module deploys an AWS Lambda function that sends weekly AWS budget information to a Slack channel through a webhook. The Lambda function collects cost data from AWS Cost Explorer and formats a detailed budget report including:

- Weekly cost comparison (current week vs previous week)
- Top 5 services with the largest cost changes
- Top 5 services with the highest costs
- Month-to-date cost comparison

## Usage

```hcl
module "budget_slack_alert" {
  source = "path/to/budget-slack-alert"

  slack_alert_budget = [
    {
      name                   = "development"
      slack_webhook_url      = "https://hooks.slack.com/services/XXXXX/XXXXX/XXXXX"
      schedule_expression    = "cron(0 12 ? * MON *)"  # Every Monday at 9:00 AM BRT (12:00 UTC)
    },
    # You can add more budget alerts for different environments if needed
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| slack_alert_budget | List of budget alert configurations | list(any) | [] | yes |

## Budget Alert Configuration

Each budget alert configuration should include the following:

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | A unique name for this budget alert | string | n/a | yes |
| slack_webhook_url | The Slack webhook URL to send budget alerts | string | n/a | yes |
| schedule_expression | CloudWatch Event schedule expression for when to run the budget alert | string | "cron(0 12 ? * MON *)" | no |

## Permissions

The Lambda function requires:

- `logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents` - For CloudWatch logs
- `ce:GetCostAndUsage` - For accessing AWS Cost Explorer data

## Notes

- The default schedule is set to run every Monday at 9:00 AM Brazil time (12:00 UTC)
- The Lambda function is written in Python 3.10
- The budget report is formatted in Portuguese 