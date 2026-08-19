output "role_arns" {
    description = "ARNs of the created IAM roles"
    value       = { for k, v in aws_iam_role.this : k => v.arn }
}

output "role_names" {
    description = "Names of the created IAM roles"
    value       = { for k, v in aws_iam_role.this : k => v.name }
}