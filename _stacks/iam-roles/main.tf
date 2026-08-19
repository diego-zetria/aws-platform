###################################################
# main.tf - Main Terraform module implementation
###################################################



resource "aws_iam_role" "this" {
    for_each = var.roles

    name                 = each.value.name
    description          = each.value.description
    assume_role_policy   = each.value.assume_role_policy
    max_session_duration = each.value.max_session_duration
    tags                 = each.value.tags
}

resource "aws_iam_role_policy_attachment" "managed_policies" {
    for_each = {
        for policy in flatten([
        for role_key, role in var.roles : [
            for policy_arn in role.managed_policy_arns : {
            role_key   = role_key
            policy_arn = policy_arn
            }
        ]
        ]) : "${policy.role_key}-${policy.policy_arn}" => policy
    }

    role       = aws_iam_role.this[each.value.role_key].name
    policy_arn = each.value.policy_arn
}

resource "aws_iam_role_policy" "inline_policies" {
    for_each = {
        for policy in flatten([
        for role_key, role in var.roles : [
            for policy_name, policy_document in role.inline_policies : {
            role_key        = role_key
            policy_name     = policy_name
            policy_document = policy_document
            }
        ]
        ]) : "${policy.role_key}-${policy.policy_name}" => policy
    }

    name   = each.value.policy_name
    role   = aws_iam_role.this[each.value.role_key].name
    policy = each.value.policy_document
}