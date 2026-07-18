#how many availability zones do we have
data "aws_availability_zones" "available" {
  state = "available"
}

#new vpc
resource "aws_vpc" "devops-vpc" {
  cidr_block = "10.128.0.0/16"
  tags = {
    Name = "devops-vpc"
  }
}

#create subnets
resource "aws_subnet" "devops-subnet-public" {
  count                   = length(data.aws_availability_zones.available.names)
  vpc_id                  = aws_vpc.devops-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.devops-vpc.cidr_block, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "devops-subnet-public-${count.index + 1}"
  }
}

resource "aws_subnet" "devops-subnet-private" {
  count                   = length(data.aws_availability_zones.available.names)
  vpc_id                  = aws_vpc.devops-vpc.id
  cidr_block              = cidrsubnet(aws_vpc.devops-vpc.cidr_block, 8, count.index + 3)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false
  tags = {
    Name = "devops-subnet-private-${count.index + 1}"
  }
}

#create ig and nat
resource "aws_internet_gateway" "devops-ig" {
  vpc_id = aws_vpc.devops-vpc.id
  tags = {
    Name = "devops-ig"
  }
}
resource "aws_eip" "devops-nat-eip" {
  domain = "vpc"
  tags = {
    Name = "devops-nat-eip"
  }
}

resource "aws_nat_gateway" "devops-nat-gateway" {
  allocation_id = aws_eip.devops-nat-eip.id
  subnet_id     = aws_subnet.devops-subnet-private[0].id
  depends_on    = [aws_internet_gateway.devops-ig, aws_eip.devops-nat-eip]
  tags = {
    Name = "devops-nat-gateway"
  }
}

#create route tables
resource "aws_route_table" "devops-public-rt" {
  vpc_id = aws_vpc.devops-vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.devops-ig.id
  }
  tags = {
    Name = "devops-public-rt"
  }
}
resource "aws_route_table" "devops-private-rt" {
  vpc_id = aws_vpc.devops-vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.devops-nat-gateway.id
  }
  tags = {
    Name = "devops-private-rt"
  }
}

resource "aws_route_table_association" "devops-public-rt-assoc" {
  count          = length(data.aws_availability_zones.available.names)
  subnet_id      = aws_subnet.devops-subnet-public[count.index].id
  route_table_id = aws_route_table.devops-public-rt.id
}
resource "aws_route_table_association" "devops-private-rt-assoc" {
  count          = length(data.aws_availability_zones.available.names)
  subnet_id      = aws_subnet.devops-subnet-private[count.index].id
  route_table_id = aws_route_table.devops-private-rt.id
}
#create sg
resource "aws_security_group" "devops-public-sg" {
  name        = "devops-public-sg"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id      = aws_vpc.devops-vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "devops-public-sg"
  }
}

resource "aws_security_group" "devops-private-sg" {
  name        = "devops-private-sg"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id      = aws_vpc.devops-vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "devops-private-sg"
  }
}

#deploy ec2 instances with webserver
resource "aws_instance" "devops-instance-public" {
  depends_on = [aws_vpc.devops-vpc, aws_internet_gateway.devops-ig, aws_nat_gateway.devops-nat-gateway]
  count      = 3
  ami        = "ami-0e38835daf6b8a2b9"

  instance_type   = "t3.micro"
  key_name        = "testing"
  security_groups = [aws_security_group.devops-public-sg.id]
  subnet_id       = aws_subnet.devops-subnet-public[count.index].id
  user_data       = file("setup1.sh")
}

resource "aws_instance" "devops-instance-private" {
  depends_on = [aws_vpc.devops-vpc, aws_internet_gateway.devops-ig, aws_nat_gateway.devops-nat-gateway]
  count      = 3
  ami        = "ami-0e38835daf6b8a2b9"

  instance_type   = "t3.micro"
  key_name        = "testing"
  security_groups = [aws_security_group.devops-private-sg.id]
  subnet_id       = aws_subnet.devops-subnet-private[count.index].id
  user_data       = file("setup2.sh")
}

#print output - urls
output "public_instance_urls" {
  value = [for i in aws_instance.devops-instance-public : "http://${i.public_ip}"]
}


