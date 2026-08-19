resource "null_resource" "build_lambda_package" {
  count = var.telegram_bot_token == "" ? 0 : 1
  
  triggers = {
    lambda_source = filemd5("${path.module}/lambda/telegram-sns.py")
    build_script = filemd5("${path.module}/lambda/build_lambda_package.sh")
  }

  provisioner "local-exec" {
    command = "cd ${path.module}/lambda && ./build_lambda_package.sh"
  }
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}