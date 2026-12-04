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

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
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