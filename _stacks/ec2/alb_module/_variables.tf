variable "name" {
  type = string
  default = "default"
  description = "Name for the EC2 ALB"
}

variable "alb" {
  default     = true
  description = "Whether to deploy an ALB or not with the cluster."
}
variable "alb_ssl_policy" {
  default     = "ELBSecurityPolicy-2016-08"
  type        = string
  description = "The name of the SSL Policy for the listener. Required if protocol is HTTPS or TLS."
}
variable "certificate_arn" {
  default = ""
}

variable "alb_test_listener" {
  type        = bool
  default     = true
  description = "Enables a second listener on ports 8080 and 8443 for a phased deploy/cutover (blue/green)"
}
variable "idle_timeout" {
  type        = number
  default     = 400
  description = "IDLE time for ALB on seconds."
}
variable "alb_drop_invalid_header_fields" {
  default     = true
  type        = bool
  description = "Indicates whether HTTP headers with invalid header fields are removed by the load balancer (true) or routed to targets (false)."
}
variable "alb_enable_deletion_protection" {
  default     = false
  description = "Enable deletion protection for ALBs"
}
variable "lb_access_logs_bucket" {
  type        = string
  default     = ""
  description = "Bucket to store logs from lb access."
}
variable "lb_access_logs_prefix" {
  type        = string
  default     = ""
  description = "Bucket prefix to store lb access logs."
}
variable "public_subnet_ids" {
  type        = list(string)
  description = "List of public subnet IDs for ECS ALB."
  default = [ "" ]
}
variable "alb_sg_allow_alb_test_listener" {
  default     = true
  description = "Whether to allow world access to the test listeners"
}
variable "alb_sg_allow_egress_https_world" {
  default     = true
  description = "Whether to allow ALB to access HTTPS endpoints - needed when using OIDC authentication"
}
variable "tags" {
  description = "Map of tags that will be added to created resources. By default resources will be tagged with terraform=true."
  type        = map(string)
  default     = {}
}
variable "vpc_id" {
  type        = string
  description = "ID of the VPC where the EC2 instance will be launched"
  default = ""
}

variable "hosted_zone" {
  type        = string
  description = "ID of the hosted zone where the Route53 DNS record for the EC2 Instance will be created"
  default = ""
}
variable "private_zone_hosted_zone" {
  type        = bool
  description = "ID of the hosted zone where the Route53 DNS record for the EC2 Instance is or not private"
  default = false
}
variable "extra_certificate_arns" {
  type        = list(string)
  description = "Extra ACM certificates to add to ALB Listeners"
  default     = []
}