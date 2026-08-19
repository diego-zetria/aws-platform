# variable "apps" {
#   type = any
# }
# variable "apps_nlb" {
#   type = any
# }
# variable "workers" {
#   type = any
# }

variable "ecs" {
  description = "ECS configurations"
  type = any #list(object({
    # name                          = string
    # certificate_arn               = string
    # asg_min                       = number
    # asg_max                       = number
    # create_efs                    = bool
    # alb                           = bool
    # create_iam_service_linked_role = bool
    # private_subnet_ids            = list(string)
    # public_subnet_ids             = list(string)
    # secure_subnet_ids             = list(string)
    # vpc_id                        = string
  # }))
}