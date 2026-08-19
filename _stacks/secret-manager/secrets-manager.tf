data "aws_kms_alias" "existing_secretsmanager_alias" {
  name = "alias/secretsmanager"
  count = var.use_existing_kms_key ? 1 : 0
}

locals {
  kms_key_id = var.use_existing_kms_key ? data.aws_kms_alias.existing_secretsmanager_alias[0].target_key_id : aws_kms_key.secretsmanager_key[0].id
}

resource "aws_kms_key" "secretsmanager_key" {
  count                   = var.use_existing_kms_key ? 0 : 1
  enable_key_rotation     = true
  description             = "alias/secretsmanager"
}

resource "aws_kms_alias" "secretsmanager_alias" {
  count                   = var.use_existing_kms_key ? 0 : 1
  name                    = "alias/secretsmanager"
  target_key_id           = aws_kms_key.secretsmanager_key[0].key_id
}

resource "aws_secretsmanager_secret" "secretsmanager" {
  for_each                = { for secret in var.secrets : secret.name => secret }

  name                    = each.value.name
  description             = try(each.value.description, null)
  kms_key_id              = local.kms_key_id
  recovery_window_in_days = 0
}