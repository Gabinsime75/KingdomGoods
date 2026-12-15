# Place dev MySQL in the private data subnets with access from EKS.
module "mysql" {
  source = "../../../modules/rds-mysql"

  identifier             = "kingdomgoods-dev-mysql"
  instance_class         = "db.t4g.micro"
  multi_az               = false
  db_subnet_group_name   = aws_db_subnet_group.dev.name
  vpc_security_group_ids = [aws_security_group.mysql.id]
  max_connections        = 60
}