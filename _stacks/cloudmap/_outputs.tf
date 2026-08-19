output "cloudmap_outputs" {
    value = {
        for key, cloudmap in module.cloudmap :
        key => {
            private_ns_id                   = cloudmap.private_ns_id
            private_ns_arn                  = cloudmap.private_ns_arn
            service_discovery_arn           = cloudmap.service_discovery_arn
        }
    }
    description = "Outputs from the Cloudmap Module for use in ECS module."
}

