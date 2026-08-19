variable "users" {
  description = "List of IAM users to create with their configurations"
  type = list(object({
    name = string
    policy_json = optional(any, {})
    managed_policy_arns = optional(list(string), [])
    use_inline_policy = optional(bool, true)
  }))
  
  validation {
    condition = alltrue([
      for user in var.users : 
      try(startswith(jsonencode(user.policy_json), "{"), true)
    ])
    error_message = "Each user's policy_json must be an object or map value."
  }
}
