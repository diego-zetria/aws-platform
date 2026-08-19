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
      name = "/ecs/n8n"
      description: "Secret to be used by N8N ecs service"
    },
    {
      name = "/ecs/crawl4ai"
      description: "Secret to be used by crawl4ai ecs service"
    },
    {
      name = "/ecs/n8n-editor"
      description: "Secret to be used by N8N Editor service"
    },
    {
      name = "/ecs/n8n-worker"
      description: "Secret to be used by N8N Worker service"
    },
    {
      name = "/ecs/n8n-webhook"
      description: "Secret to be used by N8N Webhook service"
    },
    {
      name = "/ecs/zetfy-app"
      description: "Secret to be used by Zetfy App service"
    },
    {
      name = "/ecs/tracking-app-app-dev"
      description: "Secret to be used by TrackingApp App Dev service"
    }
  ]
}