output "user_arns" {
  description = "Map of created IAM user ARNs, keyed by user name."
  value       = { for k, user in aws_iam_user.user : k => user.arn }
}

output "policy_arns" {
  description = "Map of created IAM policy ARNs, keyed by user name."
  value       = { for k, policy in aws_iam_policy.policy : k => policy.arn }
} 