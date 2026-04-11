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

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "cms-eks-cluster"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes (t3.small minimum recommended)"
  type        = string
  default     = "t3.small"   # 2 vCPU, 2 GB RAM — t2.micro is too small for EKS
}

variable "desired_node_count" {
  description = "Number of EKS worker nodes"
  type        = number
  default     = 1   # Keep at 1 to minimise cost during learning
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.29"
}

