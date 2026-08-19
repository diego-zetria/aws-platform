resource "aws_iam_role" "ec2_role" {
  name               = "ec2-${var.environment_name}-${var.name}"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_enable" {
  count = var.ssm_enabled ? 1 : 0

  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
resource "aws_iam_role_policy_attachment" "ec2_monitoring_enable" {
  count = var.monitoring ? 1 : 0

  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_role_policy_attachment" "ec2_ssm_patch_enable" {
  count = var.ssm_enabled ? 1 : 0

  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMPatchAssociation"
}

resource "aws_iam_instance_profile" "ec2_iam_profile" {
  name = "ec2-${var.environment_name}-${var.name}"
  role = aws_iam_role.ec2_role.name
}

resource "aws_iam_role_policy" "custom_roles" {
  for_each = { for policy in try(var.custom_roles.policies,[]) : policy.name => policy }
  name     = "${each.value.name}-${var.name}"
  role     = aws_iam_role.ec2_role.name

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ${jsonencode(each.value.actions)},
      "Resource": ${jsonencode(each.value.resources)}
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "ec2_managed_policies" {
  count      = try(var.custom_roles.enabled,false) ? length(try(var.custom_roles.managed_policies, [])) : 0
  role       = aws_iam_role.ec2_role.name
  policy_arn = element(var.custom_roles.managed_policies, count.index)
}
