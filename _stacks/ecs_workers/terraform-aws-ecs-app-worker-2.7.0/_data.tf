data "aws_iam_account_alias" "current" {
  count = var.alarm_prefix == "" ? 1 : 0
}

data "aws_region" "current" {}

data "aws_kms_key" "secretsmanager" {
  count  = var.enable_kms_key ? 1 : 0
  key_id = "alias/secretsmanager"
}
