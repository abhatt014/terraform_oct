

# 2. Primary bucket — uses the default provider automatically
resource "aws_s3_bucket" "primary_data" {
  bucket = "devcore-primary-data-in-2026"
}
resource "aws_s3_bucket" "newbucket" {
  bucket = "devcore-legacy-data1"
}

output "primary_bucket_region" {
  value = aws_s3_bucket.primary_data.region
}


