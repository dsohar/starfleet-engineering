terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "federation" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "federation"
  }
}

resource "aws_subnet" "federation_public" {
  vpc_id     = aws_vpc.federation.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "federation-public"
  }
}

resource "aws_internet_gateway" "federation" {
  vpc_id = aws_vpc.federation.id

  tags = {
    Name = "federation-gateway"
  }
}

resource "aws_route_table" "federation_public" {
  vpc_id = aws_vpc.federation.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.federation.id
  }

  tags = {
    Name = "federation-public-routes"
  }
}

resource "aws_route_table_association" "federation_public" {
  subnet_id      = aws_subnet.federation_public.id
  route_table_id = aws_route_table.federation_public.id
}

resource "aws_key_pair" "builder" {
  key_name   = "starfleet-builder"
  public_key = file(pathexpand("~/.ssh/starfleet-builder.pub"))

  tags = {
    Name = "starfleet-builder"
  }
}

resource "aws_security_group" "builder" {
  name        = "federation-builder"
  description = "Restricted access to the Starfleet builder"
  vpc_id      = aws_vpc.federation.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ip]
  }

  ingress {
    description = "Application ingress"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ip]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "federation-builder"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical AWS ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "builder" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.federation_public.id
  vpc_security_group_ids = [aws_security_group.builder.id]
  key_name               = aws_key_pair.builder.key_name

  root_block_device {
    volume_type = "gp3"
    volume_size = 30
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "builder"
  }
}

resource "aws_eip" "builder" {
  domain   = "vpc"
  instance = aws_instance.builder.id

  depends_on = [aws_internet_gateway.federation]

  tags = {
    Name = "federation-builder-ip"
  }
}

output "builder_public_ip" {
  description = "Elastic IP address of the builder instance"
  value       = aws_eip.builder.public_ip
}