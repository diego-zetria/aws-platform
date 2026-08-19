output "network_outputs" {
    value = {
        for key, network in module.network :
        key => {
        cidr_block                     = network.cidr_block
        db_subnet_group_private_id     = network.db_subnet_group_private_id
        db_subnet_group_public_id      = network.db_subnet_group_public_id
        db_subnet_group_secure_id      = network.db_subnet_group_secure_id
        firewall_subnet_cidrs          = network.firewall_subnet_cidrs
        firewall_subnet_ids            = network.firewall_subnet_ids
        internet_gateway_id            = network.internet_gateway_id
        nat_gateway_ids                = network.nat_gateway_ids
        private_nacl_id                = network.private_nacl_id
        private_route_table_id         = network.private_route_table_id
        private_subnet_cidrs           = network.private_subnet_cidrs
        private_subnet_ids             = network.private_subnet_ids
        public_nacl_id                 = network.public_nacl_id
        public_route_table_id          = network.public_route_table_id
        public_subnet_cidrs            = network.public_subnet_cidrs
        public_subnet_ids              = network.public_subnet_ids
        secure_db_subnet               = network.secure_db_subnet
        secure_nacl_id                 = network.secure_nacl_id
        secure_route_table_id          = network.secure_route_table_id
        secure_subnet_cidrs            = network.secure_subnet_cidrs
        secure_subnet_ids              = network.secure_subnet_ids
        transit_nacl_id                = network.transit_nacl_id
        transit_route_table_id         = network.transit_route_table_id
        vpc_id                         = network.vpc_id
        }
    }
    description = "Aggregated network module outputs for Terragrunt."
}
