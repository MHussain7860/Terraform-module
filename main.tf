resource "aws_vpc" "dev-vpc" {
  cidr_block       = var.vpc-cidr_block
  enable_dns_hostnames = "true"

  tags = {
    Name = var.vpc-name
    env = var.environment
  }
}
resource "aws_internet_gateway" "dev-igw" {
  vpc_id = aws_vpc.dev-vpc.id

  tags = {
    Name = var.igwname
    env = var.environment
  }
}
resource "aws_subnet" "dev-public" {
  vpc_id     = aws_vpc.dev-vpc.id
  cidr_block = var.subnet-cidr

  tags = {
    Name = var.subnet1
    env = var.environment
  }
}

resource "aws_route_table" "dev-rt" {
  vpc_id = aws_vpc.dev-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dev-igw.id
  }
}

resource "aws_route_table_association" "dev-rta" {
  subnet_id      = aws_subnet.dev-public.id
  route_table_id = aws_route_table.dev-rt.id
}


resource "aws_security_group" "allow_tls" {
  name        = "allow_tls"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.dev-vpc.id


    ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    }

   tags = {
      Name = "allow_tls"
  }
}

 resource "aws_instance" "web-1" {
    ami = var.ami

    instance_type = var.instancetype
     key_name = var.keyname
     subnet_id = "${aws_subnet.dev-public.id}"
     vpc_security_group_ids = ["${aws_security_group.allow_tls.id}"]
     associate_public_ip_address = true
     tags = {
         Name = var.ec2name
         Env = var.environment
         Owner = "malik"
        CostCenter = "ABCD"
     }
      user_data = file("/home/ubuntu/nginx.sh")
}
