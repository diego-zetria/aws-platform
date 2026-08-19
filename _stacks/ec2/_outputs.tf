output "alb_outputs" {
    value = {
      for key, alb in module.alb :
      key => {
      alb_id                                  = alb.alb_id
      alb_arn                                 = alb.alb_arn
      alb_dns_name                            = alb.alb_dns_name
      alb_zone_id                             = alb.alb_zone_id
      alb_listener_https_arn                  = alb.alb_listener_https_arn
      alb_listener_test_traffic_arn           = alb.alb_listener_test_traffic_arn
      alb_secgrp_id                           = alb.alb_secgrp_id
    }
  }
  description = "Outputs from the ALB module module for use in EC2 module."
}

