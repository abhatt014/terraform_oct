# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}
provider "aws" {
  alias  = "another_region"
  region = "us-east-1"
}