data "aws_acm_certificate" "cert" {
  for_each = { for app in try(var.apps, []) : app.name => app if try(app.enabled, false) == true }
  
  domain   = try(each.value.hosted_zone, "")
  statuses = ["ISSUED"]
  
  # ACM certificates for CloudFront must be in us-east-1
  provider = aws.us-east-1
}
