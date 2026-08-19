variable "secrets" {
  type = any
  default = []
}

variable "use_existing_kms_key" {
  description = "Whether to use an existing KMS key with alias/secretsmanager"
  type        = bool
  default     = false
}