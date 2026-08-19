module "budget_slack_alert" {
    for_each                    = { for budget in try(var.slack_alert_budget, []) : budget.name => budget if budget.enabled }
    source                      = "./budget-slack-alert"
    slack_webhook_url           = try(each.value.slack_webhook_url, "")
    schedule_expression         = try(each.value.schedule_expression, "cron(0 12 ? * MON *)")
}