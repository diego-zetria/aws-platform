resource "aws_iam_role" "backup_role" {
  count = var.account_type == local.account_type.workload ? 1 : 0

  name_prefix        = "aws-backup-"
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": ["sts:AssumeRole"],
      "Effect": "allow",
      "Principal": {
        "Service": ["backup.amazonaws.com"]
      }
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "backup_policy_attach" {
  for_each = var.account_type == local.account_type.workload ? toset(var.backup_policies) : []

  policy_arn = each.value
  role       = aws_iam_role.backup_role[0].name
}

# Add CloudWatch Events permissions for AWS Backup
resource "aws_iam_policy" "backup_events_policy" {
  count = var.account_type == local.account_type.workload ? 1 : 0
  
  name        = "${var.name}-AWSBackupEventsPolicy"
  description = "Policy to allow AWS Backup to manage CloudWatch Events rules"
  
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "events:DeleteRule",
        "events:DescribeRule",
        "events:PutRule",
        "events:PutTargets",
        "events:RemoveTargets"
      ],
      "Resource": "*"
    }
  ]
}
POLICY
}

# Add enhanced S3 backup permissions
resource "aws_iam_policy" "enhanced_s3_backup_policy" {
  count = var.account_type == local.account_type.workload ? 1 : 0
  
  name        = "${var.name}-EnhancedAWSBackupS3Policy"
  description = "Enhanced policy to allow AWS Backup to fully manage S3 bucket backups"
  
  policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetInventoryConfiguration",
        "s3:PutInventoryConfiguration",
        "s3:ListBucketVersions",
        "s3:ListBucket",
        "s3:GetBucketVersioning",
        "s3:GetBucketNotification",
        "s3:PutBucketNotification",
        "s3:GetBucketLocation",
        "s3:GetBucketTagging"
      ],
      "Resource": "arn:aws:s3:::*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion",
        "s3:GetObjectVersionTagging"
      ],
      "Resource": "arn:aws:s3:::*/*"
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "backup_events_policy_attach" {
  count      = var.account_type == local.account_type.workload ? 1 : 0
  
  policy_arn = aws_iam_policy.backup_events_policy[0].arn
  role       = aws_iam_role.backup_role[0].name
}

resource "aws_iam_role_policy_attachment" "enhanced_s3_backup_policy_attach" {
  count      = var.account_type == local.account_type.workload ? 1 : 0
  
  policy_arn = aws_iam_policy.enhanced_s3_backup_policy[0].arn
  role       = aws_iam_role.backup_role[0].name
}

variable "backup_policies" {
  type = list(string)
  default = [  "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup", "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Backup" ]
}