variable "roles" {
  description = "Map of roles to be created with their configs"
  type = map(object({
    name                 = string
    description          = optional(string, "")
    managed_policy_arns  = optional(list(string), [])
    inline_policies      = optional(map(string), {})
    max_session_duration = optional(number, 3600)
    tags                 = optional(map(string), {})
    assume_role_policy   = string
  }))
}