terraform {
  source                                  = "${get_parent_terragrunt_dir("root")}/../_stacks/secret-manager"
}
include "root" {
  path                                    = find_in_parent_folders("root.hcl")
}
include "common_vars" {
  path                                    = find_in_parent_folders("common_vars.hcl")
  expose                                  = true
}

inputs                                    = {
  org_name                                = include.common_vars.locals.org_name
  name                                    = "secrets"
  use_existing_kms_key                    = true
  secrets                                 = [
    {
      name = "/ecs/n8n-editor-prod"
      description: "Secret to be used by N8N Editor Prod service"
    },
    {
      name = "/ecs/n8n-worker-prod"
      description: "Secret to be used by N8N Worker Prod service"
    },
    {
      name = "/ecs/n8n-webhook-prod"
      description: "Secret to be used by N8N Webhook Prod service"
    },
    {
      name = "/ecs/zetfy-app-prod"
      description: "Secret to be used by Zetfy App Prod service"
    },
    {
      name = "/ecs/myapp-back-prod"
      description: "Secret to be used by Zetfy Backend Prod service"
    },
    {
      name = "/ecs/tracking-app-app-prod"
      description: "Secret to be used by TrackingApp App prod service"
    },
    {
      name = "/ecs/snacks-app-prod"
      description: "Secret to be used by Snacks App prod service"
    }
  ]
}