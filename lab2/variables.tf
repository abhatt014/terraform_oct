variable "instance_type" {
  description = "Instance type to use"
  type        = string
  default     = "t3.micro"
}
variable "ami" {
  description = "AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0e38835daf6b8a2b9"
}

variable "instance_name" {
  description = "name of the instance"
  type        = string
  default     = "Terraform-Lab-2"
}
variable "project" {
  description = "Project name"
  type        = string
  default     = "devcore"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "non-prod"
}
locals {
 # Standard naming convention
 name_prefix = "${var.project}-${var.environment}"

}
variable "ingress_ports" {
  type = list(number)
  default = [22,80,443,5000,8000]
}