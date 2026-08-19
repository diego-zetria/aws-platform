module "cf_static_site" {
    for_each                        = { for app in try(var.apps, []) : app.name => app if try(app.enabled, false) == true }
    source                          = "./terraform-aws-static-app"
    
    providers = {
        aws.us-east-1 = aws.us-east-1
    }
    
    name                            = try(each.value.name, "default")
    s3_bucket_id                    = try(each.value.s3_bucket_id, "")
    hostnames                       = try(each.value.hostnames, [])
    hosted_zone                     = try(each.value.hosted_zone, "")
    certificate_arn                 = try(data.aws_acm_certificate.cert[each.key].arn, each.value.certificate_arn, "")
    
    # Optional variables with sensible defaults or using try()
    hostname_create                 = try(each.value.hostname_create, true)
    hostname_alias                  = try(each.value.hostname_alias, false)
    cloudfront_forward_headers      = try(each.value.cloudfront_forward_headers, ["*"])
    cloudfront_logging_bucket       = try(each.value.cloudfront_logging_bucket, "")
    cloudfront_logging_prefix       = try(each.value.cloudfront_logging_prefix, "")
    cloudfront_origin_keepalive_timeout = try(each.value.cloudfront_origin_keepalive_timeout, 5)
    cloudfront_origin_read_timeout  = try(each.value.cloudfront_origin_read_timeout, 30)
    minimum_protocol_version        = try(each.value.minimum_protocol_version, "TLSv1.2_2019")
    restriction_type                = try(each.value.restriction_type, "none")
    restriction_location            = try(each.value.restriction_location, [])
    cloudfront_web_acl_id          = try(each.value.cloudfront_web_acl_id, "")
    default_root_object            = try(each.value.default_root_object, "index.html")
    dynamic_custom_origin_config   = try(each.value.dynamic_custom_origin_config, [])
    dynamic_ordered_cache_behavior = try(each.value.dynamic_ordered_cache_behavior, [])
    module_enabled                 = try(each.value.module_enabled, true)
    default_cache_behavior_forward_query_string = try(each.value.default_cache_behavior_forward_query_string, true)
    default_cache_behavior_forward_headers = try(each.value.default_cache_behavior_forward_headers, ["Access-Control-Request-Headers", "Access-Control-Request-Method", "Origin"])
    default_cache_behavior_cookies_forward = try(each.value.default_cache_behavior_cookies_forward, "all")
    default_cache_behavior_allowed_methods = try(each.value.default_cache_behavior_allowed_methods, ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"])
    default_cache_behavior_response_headers_id = try(each.value.default_cache_behavior_response_headers_id, "")
    wait_for_deployment            = try(each.value.wait_for_deployment, false)
    response_page_path             = try(each.value.response_page_path, "/index.html")
    lambda_edge                    = try(each.value.lambda_edge, [])
    default_threshold              = try(each.value.default_threshold, 5)
    default_evaluation_periods    = try(each.value.default_evaluation_periods, 2)
    default_period                 = try(each.value.default_period, 60)
    default_comparison_operator    = try(each.value.default_comparison_operator, "GreaterThanOrEqualToThreshold")
    default_statistic              = try(each.value.default_statistic, "Average")
    alarms                         = try(each.value.alarms, {})
    trusted_key_groups             = try(each.value.trusted_key_groups, [])
}