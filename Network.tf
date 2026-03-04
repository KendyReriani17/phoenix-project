# 1. Create the VPC
resource "aws_vpc" "phoenix_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "phoenix-vpc" }
}

# 2. Create an Internet Gateway (so the instance can talk to the world)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.phoenix_vpc.id
}

# 3. Create a Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.phoenix_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
}

# 4. Route Table (Connects Subnet to Internet)
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.phoenix_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}