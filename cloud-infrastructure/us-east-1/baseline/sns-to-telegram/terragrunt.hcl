terraform {
  source                           = "${get_parent_terragrunt_dir("root")}/../_stacks/sns-to-telegram"
}

include "root" {
  path                             = find_in_parent_folders("root.hcl")
}

include "common_vars" {
  path                             = find_in_parent_folders("common_vars.hcl")
  expose                           = true
}

locals {
  allowed_account_ids             = [
    "${include.common_vars.locals.aws_account_id}"
  ]
}

inputs                            = {
  org_name                        = include.common_vars.locals.org_name
  name                            = "sns-telegram"

  sns                             = [
    {
      enabled                     = true
      name                        = "aws-alerts"
      telegram_bot_token          = ""  # Add your Telegram bot token here (via env/SSM — never commit it)
      telegram_chat_id            = ""  # Add your Telegram chat ID here
      allow_from_account_ids      = local.allowed_account_ids
    }
  ]
}