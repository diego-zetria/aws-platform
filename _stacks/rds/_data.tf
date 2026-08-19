# data "aws_kms_key" "rds_db" {
#     for_each = { for db in try(var.dbs, []) : db.name => db }
#     key_id   = "alias/${try(each.value.kms_name, "")}"
# }
