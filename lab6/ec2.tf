
# 4. Define the Resource
resource "aws_instance" "my_first_server" {
  ami           = var.ami 
  instance_type = lookup(var.instance_sizes, terraform.workspace, var.instance_sizes["default"])
  key_name      = "terraform-key-pair"
  security_groups = ["allow_ssh_http"]
# 5- storage 10gb gp3
    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }
    
    
# 6- userdata - setup-webserver.sh
  tags = {
    Name = "${terraform.workspace}-${var.instance_name}"
    env = "${terraform.workspace}"
  }
}


