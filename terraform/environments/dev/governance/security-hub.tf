# Enable regional Security Hub CSPM for KingdomGoods dev.
resource "aws_securityhub_account" "dev" {
  enable_default_standards = false
  auto_enable_controls     = false

  depends_on = [aws_config_configuration_recorder_status.dev]
}