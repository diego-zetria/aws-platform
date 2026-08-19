module "sns_telegram" {
  for_each                                  = { for sns in try(var.sns, []) : sns.name => sns if try(sns.enabled, false) == true }
  source                                    = "./sns-telegram/sns-telegram"
  sns_topic_name                            = try(each.value.name, "")
  telegram_bot_token                        = try(each.value.telegram_bot_token, "")
  telegram_chat_id                          = try(each.value.telegram_chat_id, "")
  email                                     = try(each.value.email, [])
  account_ids                               = try(each.value.allow_from_account_ids, [])
  sns_kms_encryption                        = try(each.value.sns_kms_encryption, false)
}