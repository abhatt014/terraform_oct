variable "instance_sizes" {
  type = map(string)
    default = {
        "default" = "t3.micro"
        "dev" = "t3.medium"
        "prod" = "t3.large"
    }
}


variable "ami" {
  description = "AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0e38835daf6b8a2b9"
}

variable "instance_name" {
  description = "name of the instance"
  type        = string
  default     = "Terraform"
}
variable "project" {
  description = "Project name"
  type        = string
  default     = "devcore"
}

