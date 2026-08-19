data "template_file" "userdata" {
  template = var.operation_system == "rhel" ? file("${path.module}/userdata_rhel.tpl") : var.operation_system == "amazon" ? file("${path.module}/userdata_amazon.tpl") : file("${path.module}/userdata_win.tpl")
  vars = {
    userdata_extra  = var.userdata
  }
}

resource "aws_instance" "ec2" {
  ami                     = var.ami_id
  instance_type           = var.instance_type
  iam_instance_profile    = aws_iam_instance_profile.ec2_iam_profile.name
  vpc_security_group_ids  = [aws_security_group.ec2_sg.id]
  subnet_id               = var.subnet_id
  disable_api_termination = var.disable_api_termination
  ebs_optimized           = true
  hibernation             = false
  monitoring              = var.monitoring
  source_dest_check       = var.source_dest_check ? true : false

  root_block_device {
    delete_on_termination = var.volume_delete_on_termination
    encrypted   = true
    volume_size = try(var.root_volume_size, 30)
    kms_key_id = try(var.kms_key, null)
  }

  credit_specification {
    cpu_credits = "unlimited"
  }

tags = merge(
    var.tags,
    {
      Name   = var.instance_name == null ? "ec2-${var.environment_name}-${var.name}" : var.instance_name
      # Subnet = "subnet-private-A"
    }
  )
  user_data = base64encode(data.template_file.userdata.rendered)

  lifecycle {
    ignore_changes = [user_data]
  }
}
