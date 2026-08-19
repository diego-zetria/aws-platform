output "ecs_cluster_outputs" {
    value = {
      for key, ecs_cluster in module.ecs_cluster :
      key => {
      alb_arn                                 = ecs_cluster.alb_arn
      alb_dns_name                            = ecs_cluster.alb_dns_name
      alb_id                                  = ecs_cluster.alb_id
      alb_internal_arn                        = ecs_cluster.alb_internal_arn
      alb_internal_dns_name                   = ecs_cluster.alb_internal_dns_name
      alb_internal_id                         = ecs_cluster.alb_internal_id
      alb_internal_listener_https_arn         = ecs_cluster.alb_internal_listener_https_arn
      alb_internal_listener_test_traffic_arn  = ecs_cluster.alb_internal_listener_test_traffic_arn
      alb_internal_secgrp_id                  = ecs_cluster.alb_internal_secgrp_id
      alb_internal_zone_id                    = ecs_cluster.alb_internal_zone_id
      alb_listener_https_arn                  = ecs_cluster.alb_listener_https_arn
      alb_listener_test_traffic_arn           = ecs_cluster.alb_listener_test_traffic_arn
      alb_secgrp_id                           = ecs_cluster.alb_secgrp_id
      alb_zone_id                             = ecs_cluster.alb_zone_id
      nlb_public_for_alb_internal_arn         = ecs_cluster.nlb_public_for_alb_internal_arn
      nlb_public_for_alb_internal_dns    = ecs_cluster.nlb_public_for_alb_internal_dns
      ecs_arn                                 = ecs_cluster.ecs_arn
      ecs_codedeploy_iam_role_arn             = ecs_cluster.ecs_codedeploy_iam_role_arn
      ecs_iam_role_arn                        = ecs_cluster.ecs_iam_role_arn
      ecs_iam_role_name                       = ecs_cluster.ecs_iam_role_name
      ecs_id                                  = ecs_cluster.ecs_id
      ecs_name                                = ecs_cluster.ecs_name
      ecs_nodes_secgrp_id                     = ecs_cluster.ecs_nodes_secgrp_id
      ecs_service_iam_role_arn                = ecs_cluster.ecs_service_iam_role_arn
      ecs_service_iam_role_name               = ecs_cluster.ecs_service_iam_role_name
      ecs_task_iam_role_arn                   = ecs_cluster.ecs_task_iam_role_arn
      ecs_task_iam_role_name                  = ecs_cluster.ecs_task_iam_role_name
      efs_fs_id                               = ecs_cluster.efs_fs_id
      private_key_pem                         = ecs_cluster.private_key_pem
    }
  }
  description = "Outputs from the ECS cluster module for use in ECS apps module."
}

