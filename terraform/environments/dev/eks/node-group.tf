# Run the dev EKS system node group across the private application subnets.
resource "aws_eks_node_group" "system" {
  cluster_name    = aws_eks_cluster.dev.name
  node_group_name = "kingdomgoods-dev-system"
  node_role_arn   = aws_iam_role.system_nodes.arn
  subnet_ids      = local.private_application_subnet_ids

  ami_type       = "AL2023_x86_64_STANDARD"
  capacity_type  = "ON_DEMAND"
  instance_types = ["m6i.large"]
  disk_size      = 30

  scaling_config {
    min_size     = 2
    desired_size = 2
    max_size     = 3
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    "workload-tier" = "system"
  }

  depends_on = [
    aws_iam_role_policy_attachment.system_nodes,
    aws_eks_addon.vpc_cni,
  ]
}