module "network" {
    for_each                        = { for vpc in try(var.vpc, []) : vpc.name => vpc if try(vpc.enabled, false) == true }
    source                          = "git::https://github.com/DNXLabs/terraform-aws-network.git?ref=2.3.4"
    name                            = try(each.value.name, "vpc")
    vpc_cidr                        = try(each.value.vpc_cidr, "10.1.0.0/16")
    newbits                         = try(each.value.newbits, 8)
    nat                             = try(each.value.nat, false)
    multi_nat                       = try(each.value.multi_nat, false)
    create_dbsubgroup_private       = try(each.value.create_dbsubgroup_private, false)
    create_dbsubgroup_public        = try(each.value.create_dbsubgroup_public, false)
    create_dbsubgroup_secure        = try(each.value.create_dbsubgroup_secure, false)
    public_nacl_icmp                = try(each.value.public_nacl_icmp, false)
    public_nacl_inbound_tcp_ports   = try(each.value.public_nacl_inbound_tcp_ports, ["80","443","22","1194"])
    max_az                          = try(each.value.max_az, 3)
    vpc_endpoint_dynamodb_gateway   = try(each.value.vpc_endpoint_dynamodb_gateway, false)
    vpc_endpoint_s3_gateway         = try(each.value.vpc_endpoint_s3_gateway, false)
    vpc_flow_logs                   = try(each.value.vpc_flow_logs, false)
    secure_nacl_allow_public        = try(each.value.secure_nacl_allow_public, true)
}