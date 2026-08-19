terraform {
  source = "${get_parent_terragrunt_dir("root")}/../_stacks/budget"
}

include "root" {
  path                                          = find_in_parent_folders("root.hcl")
}

include "common_vars" {
  path   = find_in_parent_folders("common_vars.hcl")
  expose = true
}

inputs = {
  budget = [
    {
      org_name                             = include.common_vars.locals.org_name
      name                                 = "platform_monthly"
      enable_budget                        = true
      budget_ammount                       = "100"
      budget_email                         = ["admin@example.com", "alerts@example.com"]
      budget_threshold_percentage          = "50"
      budget_time                          = "MONTHLY"
    }
  ]

}