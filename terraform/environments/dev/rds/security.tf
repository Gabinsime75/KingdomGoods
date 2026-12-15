# Look up the security group attached to the dev EKS workers.
data "aws_eks_cluster" "dev" {
  name = "kingdomgoods-dev-eks"
}

# Give the dev MySQL instance a dedicated security group.
resource "aws_security_group" "mysql" {
  name        = "kingdomgoods-dev-mysql"
  description = "Security group for KingdomGoods dev MySQL"
  vpc_id      = data.terraform_remote_state.network.outputs.vpc_id

  tags = {
    Name = "kingdomgoods-dev-mysql"
  }
}

# Allow MySQL connections from the dev EKS cluster security group.
resource "aws_vpc_security_group_ingress_rule" "mysql_from_eks" {
  security_group_id            = aws_security_group.mysql.id
  referenced_security_group_id = data.aws_eks_cluster.dev.vpc_config[0].cluster_security_group_id
  description                  = "MySQL from the dev EKS cluster security group"
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}