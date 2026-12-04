# Allow the private dev operator host to reach the EKS API over HTTPS.
resource "aws_vpc_security_group_ingress_rule" "operator_to_cluster_api" {
  security_group_id            = aws_eks_cluster.dev.vpc_config[0].cluster_security_group_id
  referenced_security_group_id = data.aws_security_group.operator_host.id
  description                  = "HTTPS from the dev operator host to the private EKS API"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}