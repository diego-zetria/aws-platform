variable "lambda_functions" {
  description = "List of lambda function configurations"
  type = any
  # type = list(object({
  #   name                              = string
  #   source_path                       = string
  #   description                       = optional(string)
  #   handler                          = optional(string)
  #   runtime                          = optional(string)
  #   timeout                          = optional(number)
  #   memory_size                      = optional(number)
  #   environment_variables            = optional(map(string))
  #   cloudwatch_logs_retention_in_days = optional(number)
    
  #   # VPC Configuration
  #   vpc_subnet_ids                   = optional(list(string))
  #   vpc_security_group_ids           = optional(list(string))
    
  #   # IAM Policy Configuration
  #   attach_policy_statements         = optional(bool)
  #   policy_statements                = optional(map(any))
    
  #   # Lambda Permissions for triggers
  #   allowed_triggers                 = optional(map(any))
    
  #   # Event Source Mapping
  #   event_source_mapping             = optional(map(any))
    
  #   # Tags
  #   tags                             = optional(map(string))
  # }))
  default = []
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}