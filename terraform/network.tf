resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "votingapp-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "votingapp-public-subnet"
  }
}

resource "aws_subnet" "worker_private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.region}a"

  tags = {
    Name = "votingapp-worker-private-subnet"
  }

}

resource "aws_subnet" "data_private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "${var.region}a"

  tags = {
    Name = "votingapp-data-private-subnet"

  }
}

resource "aws_internet_gateway" "votingapp_gateway" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "votingapp-igw"
  }
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "votingapp-public-route-table"
  }
}

resource "aws_route" "public_internet_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.votingapp_gateway.id
}

resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_route_table.id

}

resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "votingapp-nat-eip"

  }
}

resource "aws_nat_gateway" "nat_gateway" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public.id

  depends_on = [aws_internet_gateway.votingapp_gateway]

  tags = {
    Name = "votingapp-nat-gateway"

  }
}

resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "votingapp-private-route-table"

  }
}

resource "aws_route" "private_nat_route" {
  route_table_id         = aws_route_table.private_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_gateway.id
}

resource "aws_route_table_association" "worker_private_association" {
  subnet_id      = aws_subnet.worker_private.id
  route_table_id = aws_route_table.private_route_table.id
}

resource "aws_route_table_association" "data_private_association" {
  subnet_id      = aws_subnet.data_private.id
  route_table_id = aws_route_table.private_route_table.id

}