# Define the shared MySQL baseline for KingdomGoods environments.
variable "identifier" {
  type = string
}

variable "instance_class" {
  type = string
}

variable "multi_az" {
  type = bool
}

variable "db_subnet_group_name" {
  type = string
}

variable "vpc_security_group_ids" {
  type = list(string)
}

variable "max_connections" {
  type = number
}

resource "aws_db_parameter_group" "mysql" {
  name        = "${var.identifier}-mysql84"
  family      = "mysql8.4"
  description = "TLS and connection limits for ${var.identifier}"

  parameter {
    name         = "require_secure_transport"
    value        = "ON"
    apply_method = "immediate"
  }

  parameter {
    name         = "max_connections"
    value        = tostring(var.max_connections)
    apply_method = "immediate"
  }
}

resource "aws_db_instance" "mysql" {
  identifier                 = var.identifier
  engine                     = "mysql"
  engine_version             = "8.4"
  auto_minor_version_upgrade = true
  instance_class             = var.instance_class
  multi_az                   = var.multi_az

  db_name                     = "kingdomgoods"
  username                    = "kg_admin"
  manage_master_user_password = true

  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = var.vpc_security_group_ids
  parameter_group_name   = aws_db_parameter_group.mysql.name
  publicly_accessible    = false
  port                   = 3306

  allocated_storage         = 20
  storage_type              = "gp3"
  storage_encrypted         = true
  backup_retention_period   = 7
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.identifier}-final"
}