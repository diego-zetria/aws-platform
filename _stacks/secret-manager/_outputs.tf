output "kms_arn" {
  value = var.use_existing_kms_key ? data.aws_kms_alias.existing_secretsmanager_alias[0].target_key_arn : aws_kms_key.secretsmanager_key[0].arn
}
output "arn" {
  value = { for k, v in aws_secretsmanager_secret.secretsmanager : k => v.arn }
}
