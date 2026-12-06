# Install the managed networking, DNS, and workload identity add-ons.
data "aws_eks_addon_version" "managed" {
  for_each = toset([
    "eks-pod-identity-agent",
    "vpc-cni",
    "coredns",
    "kube-proxy",
    "metrics-server",
  ])

  addon_name         = each.key
  kubernetes_version = local.kubernetes_version
  most_recent        = false
}

# Install the agent and VPC CNI before the system nodes join.
resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name  = aws_eks_cluster.dev.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = data.aws_eks_addon_version.managed["eks-pod-identity-agent"].version
}

resource "aws_eks_addon" "vpc_cni" {
  cluster_name  = aws_eks_cluster.dev.name
  addon_name    = "vpc-cni"
  addon_version = data.aws_eks_addon_version.managed["vpc-cni"].version

  pod_identity_association {
    service_account = "aws-node"
    role_arn        = aws_iam_role.vpc_cni.arn
  }

  depends_on = [
    aws_eks_addon.pod_identity_agent,
    aws_iam_role_policy_attachment.vpc_cni,
  ]
}

# Install DNS and service networking once the system node group is up.
resource "aws_eks_addon" "post_compute" {
  for_each = toset(["coredns", "kube-proxy", "metrics-server"])

  cluster_name  = aws_eks_cluster.dev.name
  addon_name    = each.key
  addon_version = data.aws_eks_addon_version.managed[each.key].version

  depends_on = [aws_eks_node_group.system]
}