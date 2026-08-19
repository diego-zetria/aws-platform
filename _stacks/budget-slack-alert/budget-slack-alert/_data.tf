resource "null_resource" "build_lambda_package" {
  triggers = {
    lambda_source = filemd5("${path.module}/lambda/budget-to-slack.py")
    requirements = filemd5("${path.module}/lambda/requirements.txt")
    build_script = filemd5("${path.module}/lambda/build_lambda_package.sh")
  }

  provisioner "local-exec" {
    command = "cd ${path.module}/lambda && ./build_lambda_package.sh"
  }
}

data "aws_region" "current" {}

data "aws_caller_identity" "current" {}