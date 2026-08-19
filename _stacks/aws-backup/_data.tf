# data "aws_kms_key" "backup_vault" {
#   for_each = { for backup in try(var.backup, []) : backup.name => backup if try(backup.enabled, false) == true }
#   key_id   = "alias/${try(each.value.kms_name, "")}"
# }

# data "aws_kms_alias" "backup_key" {
#   name = "alias/aws/backup"
# }
