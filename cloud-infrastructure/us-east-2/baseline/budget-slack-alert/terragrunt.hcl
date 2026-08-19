terraform {
  source = "${get_parent_terragrunt_dir("root")}/../_stacks/budget-slack-alert"
}

include "root" {
  path                                          = find_in_parent_folders("root.hcl")
}

include "common_vars" {
  path   = find_in_parent_folders("common_vars.hcl")
  expose = true
}

inputs = {
  slack_alert_budget = [
    {
      name                             = "aws-weekly-budget-alert"
      enabled                          = false
      slack_webhook_url                = ""
      # schedule_expression              = "rate(4 hours)"
    }
  ]
}