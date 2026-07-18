module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "terra-my-vpc"
  cidr = "10.128.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  private_subnets = ["10.128.1.0/24", "10.128.2.0/24", "10.128.3.0/24"]
  public_subnets  = ["10.128.101.0/24", "10.128.102.0/24", "10.128.103.0/24"]

  enable_nat_gateway = true
  

  tags = {
    Terraform = "true"
    Environment = "dev"
  }
}