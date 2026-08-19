module "budget" {
    for_each                                  = { for budget in try(var.budget, []) : budget.name => budget if try(budget.enable_budget, false) == true }
    source                                    = "./terraform-aws-budget"

    org_name                                  = try(each.value.org_name, "")
    enable_budget                             = try(each.value.enable_budget, false)
    budget_ammount                            = try(each.value.budget_ammount, "")
    budget_email                              = try(each.value.budget_email, [])
    budget_threshold_percentage               = try(each.value.budget_threshold_percentage, "60")
    budget_time                               = try(each.value.budget_time, "MONTHLY")
    sns_topic                                 = try(each.value.sns_topic, "")
}