resource "aws_security_group" "dynamic_sg" {
  name        = "dynamic_allow_ssh_http"
  description = "dynamic_Allow SSH and HTTP inbound traffic"
  vpc_id      = "vpc-06046eda0ca7a5784"
#inbound traffic - enable 22,80 - outboud traffic - allow all
  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
#outboud traffic - allow all
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 1- use pub key tranfer to ec2 - ~/.ssh/authorized_keys
resource "aws_key_pair" "terraform_key_pair" {
  key_name   = "terraform-key-pair"
  public_key = file("~/.ssh/id_rsa.pub")
}

# 2- inbound traffic - enable 22,80 - outboud traffic - allow all vpc-06046eda0ca7a5784
resource "aws_security_group" "allow_ssh_http" {
  name        = "allow_ssh_http"
  description = "Allow SSH and HTTP inbound traffic"
  vpc_id      = "vpc-06046eda0ca7a5784"
#inbound traffic - enable 22,80 - outboud traffic - allow all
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
#outboud traffic - allow all
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Define the Resource
resource "aws_instance" "my_first_server" {
  count = 2
  ami           = var.ami 
  instance_type = var.instance_type
  key_name      = aws_key_pair.terraform_key_pair.key_name
  security_groups = [aws_security_group.allow_ssh_http.name]
  user_data = file("scripts/install.sh")
# 5- storage 10gb gp3
    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }
    
    
# 6- userdata - setup-webserver.sh
  tags = {
    Name = "${local.name_prefix}-${var.instance_name}"
    env = "non-prod"
  }
}


