output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS cluster API server endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "configure_kubectl" {
  description = "Run this command to configure kubectl to talk to your EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.main.name}"
}

output "aws_account_id" {
  description = "Your AWS account ID (needed to build ECR image URIs)"
  value       = data.aws_caller_identity.current.account_id
}

output "ecr_backend_uri" {
  description = "ECR repository URI for the backend image"
  value       = aws_ecr_repository.backend.repository_url
}

output "ecr_frontend_uri" {
  description = "ECR repository URI for the frontend image"
  value       = aws_ecr_repository.frontend.repository_url
}

output "ecr_login_command" {
  description = "Run this command to authenticate Docker with ECR"
  value       = "aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.aws_region}.amazonaws.com"
}

