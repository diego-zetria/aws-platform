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
  secrets                                 = [
    {
      name = "/ecs/n8n-editor-dev"
      description: "Secret to be used by N8N Editor service"
    },
    {
      name = "/ecs/n8n-worker-dev"
      description: "Secret to be used by N8N Worker service"
    },
    {
      name = "/ecs/n8n-webhook-dev"
      description: "Secret to be used by N8N Webhook service"
    },
    {
      name = "/ecs/zetfy-app-beta"
      description: "Secret to be used by Zetfy App service"
    },
    # {
    #   name = "/ecs/myapp-back-dev"
    #   description: "Secret to be used by Zetfy Backend Dev service"
    # },
    # {
    #   name = "/ecs/zetfy-app-prod"
    #   description: "Secret to be used by Zetfy App Prod service"
    # },
    {
      name = "/ecs/tracking-app-app-dev"
      description: "Secret to be used by TrackingApp App Dev service"
    },
    {
      name = "/ecs/snacks-backoffice-front-dev"
      description: "Secret to be used by snacks-backoffice-front-dev service"
    },
    {
      name = "/ecs/snacks-backoffice-back-dev"
      description: "Secret to be used by snacks-backoffice-back-dev service"
    },
    {
      name = "/ecs/snacks-app-front-dev"
      description: "Secret to be used by snacks-app-front-dev service"
    },
    {
      name = "/ecs/snacks-app-back-dev"
      description: "Secret to be used by snacks-app-back-dev service"
    }
  ]
}