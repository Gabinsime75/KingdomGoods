resource "aws_wafv2_web_acl" "storefront" {
  provider = aws.edge
  name     = "kingdomgoods-dev-storefront"
  scope    = "CLOUDFRONT"

  default_action {
    allow {}
  }

  rule {
    name     = "ObserveManagedCommonRules"
    priority = 10

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "KingdomGoodsDevCommonRules"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "ObserveViewerRequestRate"
    priority = 20

    action {
      count {}
    }

    statement {
      rate_based_statement {
        aggregate_key_type    = "IP"
        evaluation_window_sec = 300
        limit                 = 1000
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "KingdomGoodsDevViewerRate"
      sampled_requests_enabled   = false
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "KingdomGoodsDevStorefront"
    sampled_requests_enabled   = false
  }
}
