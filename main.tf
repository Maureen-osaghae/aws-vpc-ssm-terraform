# Get AWS Region#
data "aws_region" "current" {}

# Create a Network Module (VPC)#
module "lab_vpc" {
  source = "./Modules/vpc"

  lab_vpc = {
    cidr_block            = "10.0.0.0/16"
    enable_dns_host_names = true
    enable_dns_support    = true
    availability_zones    = ["us-east-1a", "us-east-1b"]

    tags = {
      Name = "tf_main"
    }
  }
}

# Enable SSM Module#
module "ssm" {
  source = "./Modules/ssm"
}

# Security Group for VPC Endpoints#
resource "aws_security_group" "vpce_security_group" {
  vpc_id      = module.lab_vpc.vpc_resources.vpc_id
  name        = "vpce-security-group"
  description = "Allow inbound HTTPS to VPC endpoints"

  tags = {
    Name = "vpce-sg"
  }
}

# Allow VPC Endpoint HTTPS (self referencing rule for return traffic)#
resource "aws_security_group_rule" "vpce_ingress" {
  type                     = "ingress"
  description              = "Allows HTTPS traffic"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.vpce_security_group.id
  source_security_group_id = aws_security_group.vpce_security_group.id
}

# Allow HTTPS traffic from EC2 SG → VPC Endpoint SG#
resource "aws_security_group_rule" "vpce_ingress_ec2" {
  type                     = "ingress"
  description              = "Allows HTTPS traffic from EC2 instance"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.vpce_security_group.id
  source_security_group_id = aws_security_group.ssm_ec2.id
}

# Security Group for EC2 instances (to reach SSM endpoints)#

resource "aws_security_group" "ssm_ec2" {
  vpc_id      = module.lab_vpc.vpc_resources.vpc_id
  name        = "allow-ssm-for-ec2"
  description = "Allows EC2 HTTPS traffic to SSM VPC Endpoints"
}

resource "aws_security_group_rule" "ssm_ec2" {
  type              = "egress"
  description       = "Allows EC2 HTTPS traffic to anywhere (for SSM VPC Endpoints)"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.ssm_ec2.id
  cidr_blocks       = ["0.0.0.0/0"]
}

# Create VPC Endpoints for SSM#
resource "aws_vpc_endpoint" "vpc_endpoints" {
  for_each             = toset(var.vpc_endpoints) # example: ["ssm", "ssmmessages", "ec2messages"]
  vpc_id               = module.lab_vpc.vpc_resources.vpc_id
  subnet_ids           = module.lab_vpc.vpc_resources.private_subnet_ids
  service_name         = "com.amazonaws.${data.aws_region.current.id}.${each.key}"
  vpc_endpoint_type    = "Interface"
  private_dns_enabled  = true
  security_group_ids   = [aws_security_group.vpce_security_group.id]

  tags = {
    Name = "vpce_${each.key}"
  }
}

# Create EC2 Instances#
module "ec2_public1" {
  source = "./Modules/ec2"

  demo_ec2 = {
    instance_type   = "t2.micro"
    subnet_id       = module.lab_vpc.vpc_resources.public_subnet_ids[0]
    public_ip       = true
    security_groups = [aws_security_group.ssm_ec2.id]
    tags = {
      "Name" = "tf_ec2_public1"
    }
  }
}

module "ec2_private1" {
  source = "./Modules/ec2"

  demo_ec2 = {
    instance_type   = "t2.micro"
    subnet_id       = module.lab_vpc.vpc_resources.private_subnet_ids[0]
    security_groups = [aws_security_group.ssm_ec2.id]
    tags = {
      "Name" = "tf_ec2_private1"
    }
  }
}

