#
# One web 
#

#
#1) Security Group - 8080/tcp
#2) EC2
#
# 1) Security Group - 8080/tcp
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group

resource "aws_security_group" "mysg" {
  name        = "mysg"
  description = "Allow 8080,22 inbound traffic and all outbound traffic"

  tags = {
    Name = "mysg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_8080" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8080
  ip_protocol       = "tcp"
  to_port           = 8080
}
resource "aws_vpc_security_group_ingress_rule" "allow_22" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}
resource "aws_vpc_security_group_ingress_rule" "allow_80" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.mysg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}
# 2) EC2
# * Ubuntu 26.04 LTS
# * security _group
# * user_data
resource "aws_instance" "example" {
  ami                    = "ami-03a112ae6a20795ec"
  instance_type          = "t3.micro"
  key_name               = "mykeypair"
  vpc_security_group_ids = [aws_security_group.mysg.id]

  
  user_data_replace_on_change = true
 user_data = <<-EOF
    #!/bin/bash
    mkdir -p /web && cd /web
    echo 'HELLO' > index.html
    nohup python3 -m http.server 8080 &
    nohup python3 -m http.server 80 &
    EOF
}
