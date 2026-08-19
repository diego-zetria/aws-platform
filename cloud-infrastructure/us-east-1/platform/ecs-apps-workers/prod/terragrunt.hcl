terraform {
  source                                          = "${get_parent_terragrunt_dir("root")}/../_stacks/ecs_workers"
}
include "root" {
  path                                            = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                              = find_in_parent_folders("common_vars.hcl")
  expose                                            = true
}
inputs = {
  workers = {
    cluster_name                                  = "main-prod"
    enable_schedule                               = false
    schedule_cron_stop                            = "cron(0 2 ? * * *)"
    schedule_cron_start                           = "cron(0 10 ? * MON-FRI *)"
    alarm_prefix                                  = "worker"
    vpc_name                                      = "main-prod-VPC"
    # service_discovery_ns                          = dependency.cloudmap.outputs.cloudmap_outputs["ecs.internal.myapp.example.com"].private_ns_id
    cloudmap_ns_name                              = "ecs.internal.myapp.example.com"
    tags                              = {
      "Name"                            = "ecommerce-prod"
      "CostCategory"                    = "ecommerce-prod"
    }
    apps = [
      {
        name                         = "n8n-worker-prod"
        image                        = "123456789012.dkr.ecr.us-east-1.amazonaws.com/n8n:1.98.0"
        cpu                          = 256
        memory                       = 512
        autoscaling_min              = 1
        autoscaling_max              = 5
        command                      = ["worker"]
      },
      {
        name                         = "n8n-redis-prod"
        image                        = "123456789012.dkr.ecr.us-east-1.amazonaws.com/redis:7.4.4"
        cpu                          = 256
        memory                       = 512
        autoscaling_min              = 1
        autoscaling_max              = 1
        # command                      = [""]
      },
      {
        name                                        = "myapp-back-prod"
        image                                       = "${include.common_vars.locals.aws_account_id}.dkr.ecr.us-east-1.amazonaws.com/myapp-back:latest"
        cpu                                         = 512
        memory                                      = 1024
        autoscaling_min                             = 1
        autoscaling_max                             = 1
        task_role_policies                          = [
          {
            name                                    = "allow-sm-access"
            description                             = "Allows read access to Secret Manager"
            statement                               = [
              {
                sid                                 = "AllowSMGet"
                actions                             = ["secretsmanager:DescribeSecret","secretsmanager:GetSecretValue"]
                resources                           = [
                  "arn:aws:secretsmanager:${include.common_vars.locals.aws_region}:${include.common_vars.locals.aws_account_id}:secret:/ecs/myapp-back-prod*"
                ]
                effect                              = "Allow"
              },
              {
                sid                                 = "AllowAllAccess"
                actions                             = ["s3:*"]
                resources                           = ["*"]
                effect                              = "Allow"
              }
            ]
          }
        ] 
      }
    ]
  }
}
