# Enable GuardDuty for KingdomGoods dev and scope its optional protections.
resource "aws_guardduty_detector" "dev" {
  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"
}

resource "aws_guardduty_detector_feature" "dev" {
  for_each = {
    EKS_AUDIT_LOGS         = "ENABLED"
    S3_DATA_EVENTS         = "DISABLED"
    EBS_MALWARE_PROTECTION = "DISABLED"
    RDS_LOGIN_EVENTS       = "DISABLED"
    LAMBDA_NETWORK_LOGS    = "DISABLED"
    RUNTIME_MONITORING     = "DISABLED"
    AI_PROTECTION          = "DISABLED"
    AI_ANALYST             = "DISABLED"
  }

  detector_id = aws_guardduty_detector.dev.id
  name        = each.key
  status      = each.value
}