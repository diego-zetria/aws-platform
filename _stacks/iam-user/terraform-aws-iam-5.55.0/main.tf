resource "aws_iam_user" "this" {
  count = var.create_user ? 1 : 0

  name                 = var.name
  path                 = var.path
  force_destroy        = var.force_destroy
  permissions_boundary = var.permissions_boundary

  tags = var.tags
}


resource "aws_iam_user_login_profile" "this" {
  count = var.create_user && var.create_iam_user_login_profile ? 1 : 0

  user                    = aws_iam_user.this[0].name
  pgp_key                 = var.pgp_key
  password_length         = var.password_length
  password_reset_required = var.password_reset_required

  # TODO: Remove once https://github.com/hashicorp/terraform-provider-aws/issues/23567 is resolved
  lifecycle {
    ignore_changes = [password_reset_required]
  }
}

resource "aws_iam_access_key" "this" {
  count = var.create_user && var.create_iam_access_key && var.pgp_key != "" ? 1 : 0

  user    = aws_iam_user.this[0].name
  pgp_key = var.pgp_key
  status  = var.iam_access_key_status
}

resource "aws_iam_access_key" "this_no_pgp" {
  count = var.create_user && var.create_iam_access_key && var.pgp_key == "" ? 1 : 0

  user   = aws_iam_user.this[0].name
  status = var.iam_access_key_status
}

resource "aws_iam_user_ssh_key" "this" {
  count = var.create_user && var.upload_iam_user_ssh_key ? 1 : 0

  username   = aws_iam_user.this[0].name
  encoding   = var.ssh_key_encoding
  public_key = var.ssh_public_key
}

# New resource for inline policy
resource "aws_iam_user_policy" "this" {
  count = var.create_user && var.create_policy && var.use_inline_policy ? 1 : 0

  name   = var.policy_name != null ? var.policy_name : var.name
  user   = aws_iam_user.this[0].name
  policy = var.policy
}

# Original standalone policy resource (kept for backward compatibility)
resource "aws_iam_policy" "this" {
  count = var.create_user && var.create_policy && !var.use_inline_policy ? 1 : 0

  name        = var.policy_name != null ? var.policy_name : var.name
  name_prefix = var.policy_name_prefix
  path        = var.policy_path
  description = var.policy_description

  policy = var.policy

  tags = var.tags
}

resource "aws_iam_user_policy_attachment" "this" {
  for_each = { for k, v in var.policy_arns : k => v if var.create_user }

  user       = aws_iam_user.this[0].name
  policy_arn = each.value
}

resource "aws_iam_user_policy_attachment" "policy" {
  count = var.create_user && var.create_policy && !var.use_inline_policy ? 1 : 0

  user       = aws_iam_user.this[0].name
  policy_arn = aws_iam_policy.this[0].arn
}
