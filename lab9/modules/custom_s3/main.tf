resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
  tags = {
    Name        = var.bucket_name
    Managedby = "Terraform_module"
    Environment = var.environment
  }
}