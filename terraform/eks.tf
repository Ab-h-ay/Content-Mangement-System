# ─── EKS Cluster ─────────────────────────────────────────────────────────────
# EKS = Elastic Kubernetes Service — AWS-managed Kubernetes control plane.
# AWS manages the API server, etcd, scheduler. You only manage worker nodes.

resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids              = [aws_subnet.public_a.id, aws_subnet.public_b.id]
    endpoint_public_access  = true   # Allow kubectl from your local machine
    endpoint_private_access = false  # Simplicity: public-only access
  }

  # Useful logging — visible in CloudWatch (optional, free tier has limits)
  enabled_cluster_log_types = ["api", "audit"]

  # Cluster role must exist before EKS cluster can be created
  depends_on = [aws_iam_role_policy_attachment.eks_cluster_policy]

  tags = { Project = var.project_name }
}

# ─── EKS Managed Node Group ──────────────────────────────────────────────────
# Managed node groups = AWS handles patching, draining, and replacement of nodes.
# Much simpler than self-managed nodes.

resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project_name}-nodes"
  node_role_arn   = aws_iam_role.eks_node.arn
  subnet_ids      = [aws_subnet.public_a.id, aws_subnet.public_b.id]

  instance_types = [var.node_instance_type]

  # Scaling config — start small for learning, can scale up anytime
  scaling_config {
    desired_size = var.desired_node_count
    min_size     = 1
    max_size     = 3
  }

  # Optional: Use SPOT instances to reduce cost by ~70%
  # capacity_type = "SPOT"  # Uncomment to use spot instances

  # All 3 node IAM policy attachments must exist before node group is created
  depends_on = [
    aws_iam_role_policy_attachment.eks_worker_node_policy,
    aws_iam_role_policy_attachment.eks_cni_policy,
    aws_iam_role_policy_attachment.eks_ecr_policy,
  ]

  tags = { Project = var.project_name }
}
