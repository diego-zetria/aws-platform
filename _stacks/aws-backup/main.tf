module "backups" {
  for_each                                  = { for backup in try(var.backup, []) : backup.name => backup if try(backup.enabled, false) == true }
  source                                    = "./terraform-aws-backup"
  enabled                                   = try(each.value.enabled, true)
  name                                      = try(each.value.name, "default")
  selection_tag_key                         = try(each.value.selection_tag_key, "Backup")
  selection_tag_value                       = try(each.value.selection_tag_value, "true")
  min_retention_days                        = try(each.value.min_retention_days, 1)
  max_retention_days                        = try(each.value.max_retention_days, 1825)
  enable_aws_backup_vault_notifications     = try(each.value.enable_aws_backup_vault_notifications, false)
  vault_notification_sns_topic_arn          = try(each.value.vault_notification_sns_topic_arn, "")
  rules                                     = try(each.value.rules, [])
  backup_vault_events                       = try(each.value.backup_vault_events, ["BACKUP_JOB_FAILED"]) ##["BACKUP_JOB_FAILED","COPY_JOB_FAILED","S3_BACKUP_OBJECT_FAILED","BACKUP_JOB_STARTED","BACKUP_JOB_COMPLETED","BACKUP_JOB_SUCCESSFUL","BACKUP_JOB_STARTED"]
  # selection_resources                     = [for rds_instance in try(each.value.rds, []) : module.rds_db[rds_instance].db_arn]
  # vault_kms_key_arn                       = try(data.aws_kms_alias.backup_key.target_key_arn, "")
}