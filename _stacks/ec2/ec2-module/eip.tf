resource "aws_eip" "elastic" {
    count = var.create_eip ? 1 : 0
    instance = aws_instance.ec2.id
    depends_on    = [aws_instance.ec2]
    tags = merge(
        var.tags,
        {
            Name   = var.instance_name == null ? "ec2-${var.environment_name}-${var.name}" : var.instance_name
        }
    )
}