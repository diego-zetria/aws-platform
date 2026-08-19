terraform {
  source                                        = "${get_parent_terragrunt_dir("root")}/../_stacks/aws-backup"
}
include "root" {
  path                                          = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                          = find_in_parent_folders("common_vars.hcl")
  expose                                        = true
}
inputs                                          = {
  org_name                                      = include.common_vars.locals.org_name
  name                                          = "aws-backup"

  backup                                        = [
    {
      name                                      = "staging-weekly"
      enabled                                   = true
      selection_tag_key                         = "Backup"
      selection_tag_value                       = "weekly"
      min_retention_days                        = 1
      max_retention_days                        = 1825
      enable_aws_backup_vault_notifications     = false
      rules                                     = [
        {
          name                                  = "staging-weekly-backup"
          rule_name                             = "staging-weekly-backup-rule"
          completion_window                     = 120
          enable_continuous_backup              = false
          lifecycle                             = {
            cold_storage_after                  = 90
            delete_after                        = 365
          }
          schedule                              = "cron(0 5 ? * 2 *)"
          start_window                          = 60
          target_vault_name                     = "backup-vault"
        }
      ]
    }
  ]
}