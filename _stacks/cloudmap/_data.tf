data "aws_vpc" "selected" {
    for_each = { for cloudmap in var.cloudmap : cloudmap.namespace_name => cloudmap }
    tags = {
        Name = each.value.vpc_name
    }
}