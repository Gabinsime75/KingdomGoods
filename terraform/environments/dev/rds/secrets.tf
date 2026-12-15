# Reserve separate secret names for the backend and migration job.
resource "aws_secretsmanager_secret" "mysql" {
  for_each = {
    runtime   = "MySQL credentials for the KingdomGoods dev backend"
    migration = "MySQL credentials for KingdomGoods dev schema migrations"
  }

  name        = "kingdomgoods/dev/mysql-${each.key}"
  description = each.value
}