#########################
#provider
#########################
#########################
# 1. VPC 생성
# 2. IGW 생성 및 VPC에 연결
# 3. Public Subnet 생성
# 4. Public Routint Table 생성 및 연결
#########################

provider "aws" {
    region = "us-east-2"
}

#
# 1. VPC 생성
#
resource "aws_vpc" "myVPC" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "myVPC"
  }
}

#
# 2. IGW 생성 및 VPC에 연결
#
resource "aws_internet_gateway" "myGW" {
  vpc_id = aws_vpc.myVPc.id

  tags = {
    Name = "myGW"
  }
}
#
# 3. Public Subnet 생성
#
resource "aws_subnet" "mySUB" {
  vpc_id     = aws_vpc.myVPC.id
  cidr_block = "10.0.1.0/24"
  map_customer_owned_ip_on_launch = true
  tags = {
    Name = "mySUB"
  }
}
#
# 4. Public Routint Table 생성 및 연결
#

resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "10.0.1.0/24"
    gateway_id = aws_internet_gateway.myGW.id
  }

  route {
    ipv6_cidr_block        = "::/0"
    egress_only_gateway_id = aws_egress_only_internet_gateway.myGW.id
  }

  tags = {
    Name = "myPubRT"
  }
}
resource "aws_route_table_association" "myPubRTA" {
  subnet_id      = aws_subnet.mySUB.id
  route_table_id = aws_route_table.myPubRT.id
}