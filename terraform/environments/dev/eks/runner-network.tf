# Give the dev CodeBuild runner access to the private EKS API.
resource "aws_security_group" "ci_runner" {
  name        = "kingdomgoods-dev-ci-runner"
  description = "Security group for the private dev GitHub Actions runner"
  vpc_id      = local.vpc_id

  tags = {
    Name = "kingdomgoods-dev-ci-runner"
  }
}

# Let the runner reach GitHub and AWS APIs over HTTPS through the existing NAT.
resource "aws_vpc_security_group_egress_rule" "ci_runner_https" {
  security_group_id = aws_security_group.ci_runner.id
  description       = "Outbound HTTPS for GitHub Actions and AWS APIs"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# Allow connections to the private Kubernetes API from the runner group.
resource "aws_vpc_security_group_ingress_rule" "ci_runner_to_cluster_api" {
  security_group_id            = aws_eks_cluster.dev.vpc_config[0].cluster_security_group_id
  referenced_security_group_id = aws_security_group.ci_runner.id
  description                  = "HTTPS from the dev CI runner to the private EKS API"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

