module "iam_user" {
  source = "./terraform-aws-iam-5.55.0"

  for_each = { for user in var.users : user.name => user }

  name          = each.value.name
  force_destroy = true

  password_reset_required       = try(each.value.password_reset_required, false)
  create_iam_user_login_profile = try(each.value.create_iam_user_login_profile, false)
  create_iam_access_key         = try(each.value.create_iam_access_key, false)
  
  create_policy     = length(try(each.value.policy_json, {})) > 0
  use_inline_policy = try(each.value.use_inline_policy, false)
  policy_name       = try(each.value.policy_name, "iam-user-${each.value.name}")
  policy_path       = try(each.value.policy_path, "/")
  policy_description = "Policy for IAM User ${each.value.name}"
  policy            = length(try(each.value.policy_json, {})) > 0 ? jsonencode(each.value.policy_json) : ""

  policy_arns       = try(each.value.managed_policy_arns, [])
}