# Fetch the latest Amazon Linux 2023 AMI (x86_64)
data "aws_ami" "amazon_linux_latest" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*"]
  }

  filter {
    name   = "platform-details"
    values = ["Linux/UNIX"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# EC2 Instance
resource "aws_instance" "instance" {
  ami                         = data.aws_ami.amazon_linux_latest.id
  instance_type               = var.demo_ec2.instance_type
  subnet_id                   = var.demo_ec2.subnet_id
  associate_public_ip_address = var.demo_ec2.public_ip
  vpc_security_group_ids      = var.demo_ec2.security_groups
  tags                        = var.demo_ec2.tags
  ebs_optimized               = true

  root_block_device {
    encrypted = true
  }
}
