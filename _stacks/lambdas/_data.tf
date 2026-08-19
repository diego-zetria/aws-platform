data "aws_vpc" "selected" {
    tags = {
        Name = var.lambda_functions[0].vpc_name
    }
}

data "aws_subnets" "private" {
    filter {
        name   = "vpc-id"
        values = [data.aws_vpc.selected.id]
    }
    tags = {
        Scheme = "private"
    }
}