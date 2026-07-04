variable "environment" {
  description = "set the env"
  type        = string
  default     = "dev"
}

variable "departments" {
  type    = set(string)
  default = ["finance", "engineering", "hr"]

}
locals {
  bucket_prefix = var.environment == "prod" ? "amit-prod" : "amit-dev"
}

resource "aws_s3_bucket" "depts" {
  for_each = var.departments
  bucket   = "${local.bucket_prefix}-${each.value}-data-2026"
  tags = {
    env  = upper(var.environment)
    Name = "${local.bucket_prefix}-${each.value}-data-2026"
  }
}

output "all_buckets" {
  value = [for i in aws_s3_bucket.depts : i.bucket]
}