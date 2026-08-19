variable "name" {
  type        = string
  description = "Name of EC2 instance"
}

variable "instance_name" {
  type        = string
  description = "Tag Name of EC2 instance"
}

variable "environment_name" {
  type        = string
  description = "Name of the environment where the EC2 instance is going to be created"
}

# variable "account_name" {
#   type        = string
#   description = "Name of the AWS account where the EC2 instance is going to be created"
# }

variable "ssm_enabled" {
  type        = bool
  default     = false
  description = "Indicates if SSM policies are to be created or not"
}

variable "vpc_id" {
  type        = string
  description = "ID of the VPC where the EC2 instance will be launched"
}

variable "cidr_blocks" {
  type        = list(string)
  default     = []
  description = "List of subnet CIDR blocks that will have RDP access to EC2 instance"
}

variable "ingress_rules" {

}

variable "source_security_group_id" {
  type        = string
  default     = ""
  description = "ID of source security group that will have RDP access to EC2 instance"
}

variable "ami_id" {
  type        = string
  description = "ID of the AMI image that will be used to lauch the instance"
}

variable "instance_type" {
  type        = string
  default     = "t2.micro"
  description = "Instance type of the EC2 instance that will be launched"
}

variable "subnet_id" {
  type        = string
  description = "ID of the subnet where the EC2 instance will be launched"
}

variable "root_volume_size" {
  type        = number
  default     = 30
  description = "Size of the root block device for the EC2 instance in GB"
}

variable "kms_key" {
  type        = string
  default     = null
  description = "KMS key to encrypt EBS"
}

variable "source_dest_check" {
  type        = bool
  default     = true
  description = "Enables the source_dest_check"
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

variable "hostname_create" {
  type        = bool
  default     = false
  description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
}

# variable "hostname" {
#   type        = string
#   description = "Route53 DNS name record to be created for the EC2 instance"
# }

# variable "hostnames" {
#   type        = bool
#   default     = false
#   description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
# }
# variable "hostname_list_create" {
#   type        = bool
#   default     = false
#   description = "Enables the creation of a Route53 DNS record for the EC2 instance. Uses the private IP"
# }

variable "hostnames" {
  type        = list(string)
  description = "Route53 DNS name record to be created for the EC2 instance"
}

variable "disable_api_termination" {
  type        = bool
  default     = false
  description = "Enables termination of the EC2 instance via API"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Extra tags to attach to resources"
}

variable "ingress_ports_tcp" {
  type        = list(number)
  description = "List of TCP ingress ports for the EC2 instance"
}

variable "ingress_ports_udp" {
  type        = list(number)
  description = "List of UDP ingress ports for the EC2 instance"
}

variable "ingress_ports_tcp_range" {
  type        = list(any)
  description = "List of TCP ingress port ranges for the EC2 instance"
}

variable "operation_system" {
  type        = string
  description = "Specify if operation system is amazon linux (amazon), red hat (rhel) or windows"
}

variable "userdata" {
  default     = ""
  description = "Extra commands to pass to userdata."
}

variable "custom_roles" {

}

variable "volume_delete_on_termination" {

}
variable "create_eip" {
  type = bool
  default = false
  description = "Create an ELASTIC IP and associate with the instance"
}

variable "monitoring" {
  default = false
  type = bool
  description = "(Optional) If true, the launched EC2 instance will have detailed monitoring enabled. (Available since v0.6.0)"
}

####################################################################################################################################
variable "alb" {
  default     = true
  description = "Whether to deploy an ALB or not with the cluster."
}
variable "alb_ssl_policy" {
  default     = "ELBSecurityPolicy-2016-08"
  type        = string
  description = "The name of the SSL Policy for the listener. Required if protocol is HTTPS or TLS."
}
variable "certificate_arn" {}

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
}
variable "alb_sg_allow_alb_test_listener" {
  default     = true
  description = "Whether to allow world access to the test listeners"
}
variable "alb_sg_allow_egress_https_world" {
  default     = true
  description = "Whether to allow ALB to access HTTPS endpoints - needed when using OIDC authentication"
}


### listener
variable "alb_priority" {
  default     = 0
  description = "priority rules ALB (leave 0 to let terraform calculate)"
}
variable "alb_listener_https_arn" {
  description = "ALB HTTPS Listener created by ECS cluster module"
  default = ""
}
variable "port" {
  default     = 80
  description = "Port for target group to listen"
}
variable "protocol" {
  default     = "HTTP"
  description = "Protocol to use (HTTP or HTTPS)"
}
variable "healthcheck_path" {
  default = "/"
}
variable "healthcheck_interval" {
  default = "10"
}
variable "healthy_threshold" {
  default     = 3
  description = "The number of consecutive health checks successes required before considering an unhealthy target healthy"
}
variable "unhealthy_threshold" {
  default     = 3
  description = "The number of consecutive health check failures required before considering the target unhealthy"
}
variable "healthcheck_timeout" {
  default     = 5
  description = "The amount of time, in seconds, during which no response"
}
variable "healthcheck_matcher" {
  default     = 200
  description = "The HTTP codes to use when checking for a successful response from a target"
}
variable "redirects" {
  description = "Map of path redirects to add to the listener"
  default     = {}
}
variable "alb_dns_name" {
  description = "ALB DNS Name"
  default     = ""
}

variable "alb_custom_rules" {
  type = list(object({
    name        = optional(string)
    paths       = optional(list(string), [])
    hostnames   = optional(list(string), [])
    source_ips  = optional(list(string), [])
    http_header = optional(list(string), [])
    priority    = optional(number)
  }))
  default     = []
  description = "Custom loadbalance listener rule to be added with this application target group"
}