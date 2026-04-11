# Infrastructure is split into logical files:
#   vpc.tf     — VPC, public subnets, Internet Gateway, route tables
#   iam.tf     — IAM roles for EKS cluster & worker nodes
#   ecr.tf     — ECR container image registries (backend + frontend)
#   eks.tf     — EKS cluster + managed node group
#   outputs.tf — useful values printed after terraform apply

# ─── Data Sources ─────────────────────────────────────────────────────────────

# Fetch current AWS account ID (used to build ECR image URIs in outputs)
data "aws_caller_identity" "current" {}

# Fetch available AZs in the selected region (to spread subnets across AZs)
data "aws_availability_zones" "available" {
  state = "available"
}
