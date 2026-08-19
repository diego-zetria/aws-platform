module "ec2" {
  for_each                         = { for ec2 in try(var.ec2.vms, []) : ec2.name => ec2}
  source                           = "./ec2-module"
  name                             = try(each.value.name, "default")
  environment_name                 = try(each.value.environment_name, "dev")
  ami_id                           = try(each.value.ami_id, "")
  instance_name                    = try(each.value.instance_name, null)
  instance_type                    = try(each.value.instance_type, "t3.medium")
  root_volume_size                 = try(each.value.root_volume_size, 30)
  kms_key                          = try(each.value.kms_key, null)
  vpc_id                           = try(each.value.vpc_id, var.ec2.vpc_id)
  subnet_id                        = try(each.value.subnet_id[0], var.ec2.subnet_id[0], null)
  public_subnet_ids                = try(each.value.public_subnet_ids, var.ec2.public_subnet_ids, [""])
  alb                              = try(each.value.alb, var.ec2.alb, false)
  cidr_blocks                      = try(var.ec2.cidr_blocks, each.value.cidr_blocks, [""])
  ingress_rules                    = try(each.value.ingress_rules, [])
  ssm_enabled                      = try(each.value.ssm, true)
  hosted_zone                      = try(each.value.hosted_zone, var.ec2.hosted_zone)
  hostnames                        = try(each.value.hostnames, [])
  port                             = var.ec2.alb ? try(each.value.port, 80) : null
  ingress_ports_tcp                = try(each.value.ingress_ports_tcp,  [22, 80, 443])
  ingress_ports_udp                = try(each.value.ingress_ports_udp, [])
  ingress_ports_tcp_range          = try(each.value.ingress_ports_tcp_range, [])
  operation_system                 = try(each.value.operation_system, "linux")
  disable_api_termination          = try(each.value.termination_protection, false)
  source_dest_check                = try(each.value.source_dest_check, true)
  custom_roles                     = try(each.value.custom_roles, null)
  volume_delete_on_termination     = try(each.value.volume_delete_on_termination, false)
  monitoring                       = try(each.value.monitoring, false)
  tags                             = try(each.value.tags, null)
  create_eip                       = try(each.value.create_eip, false)
  userdata                         = try(each.value.userdata, "")
  certificate_arn                  = try(each.value.certificate_arn, "")
  alb_listener_https_arn           = var.ec2.alb ? module.alb[0].alb_listener_https_arn : ""
  alb_dns_name                     = var.ec2.alb ? module.alb[0].alb_dns_name : ""
  alb_custom_rules                 = try(each.value.alb_custom_rules, [])
}

module "alb" {
  count                            = var.ec2.alb ? 1 : 0
  source                           = "./alb_module"
  name                             = var.ec2.alb_name
  vpc_id                           = var.ec2.vpc_id
  hosted_zone                      = var.ec2.hosted_zone
  extra_certificate_arns           = try(var.ec2.extra_certificate_arns, [])
}