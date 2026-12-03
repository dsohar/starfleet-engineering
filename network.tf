resource "aws_vpc" "federation" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "federation"
  }
}

resource "aws_subnet" "federation_public" {
  vpc_id            = aws_vpc.federation.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = var.availability_zone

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