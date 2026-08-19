module "s3" {
    for_each                          = { for s3 in try(var.s3, []) : s3.bucket => s3 }
    source                            = "git::https://github.com/terraform-aws-modules/terraform-aws-s3-bucket.git?ref=v4.3.0"
    bucket                            = try(each.value.bucket, "")
    control_object_ownership          = try(each.value.control_object_ownership, true)
    object_ownership                  = try(each.value.object_ownership, "BucketOwnerEnforced")
    acl                               = try(each.value.acl, "private")
    tags                              = try(each.value.tags, {})
    policy                            = try(each.value.policy, "")
    versioning                        = try(each.value.versioning, false)
    attach_policy                     = try(each.value.attach_policy, false)
    lifecycle_rule                    = try(each.value.lifecycle_rule, [])
    cors_rule                         = try(each.value.cors_rule, [])
    # block_public_acls                 = try(each.value.block_public_acls, true)
    # block_public_policy               = try(each.value.block_public_policy, true)
    # ignore_public_acls                = try(each.value.ignore_public_acls, true)
    # restrict_public_buckets           = try(each.value.restrict_public_buckets, true)
}