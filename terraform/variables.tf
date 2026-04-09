variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"  # Mumbai — change to your preferred region
}

variable "project_name" {
  description = "Prefix used for all resource names"
  type        = string
  default     = "cms-devops"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"   # Free-tier eligible
}

variable "key_pair_name" {
  description = "Name of an existing EC2 Key Pair for SSH access"
  type        = string
  # Set via: export TF_VAR_key_pair_name="your-key-name"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the server (use your IP)"
  type        = string
  default     = "0.0.0.0/0"  # Restrict to your IP in production!
}
