variable "publish_dev_dns" {
  description = "Publish viewer DNS after the distribution passes HTTPS smoke tests."
  type        = bool
  default     = false
}

data "aws_route53_zone" "public" {
  provider     = aws.management
  name         = "kingdomgoods.store."
  private_zone = false
}

resource "aws_route53_record" "origin" {
  provider = aws.management
  zone_id  = data.aws_route53_zone.public.zone_id
  name     = local.origin_hostname
  type     = "A"

  alias {
    name                   = data.aws_lb.origin.dns_name
    zone_id                = data.aws_lb.origin.zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "viewer" {
  provider = aws.management
  for_each = var.publish_dev_dns ? toset(["A", "AAAA"]) : toset([])
  zone_id  = data.aws_route53_zone.public.zone_id
  name     = local.viewer_hostname
  type     = each.value

  alias {
    name                   = aws_cloudfront_distribution.storefront.domain_name
    zone_id                = aws_cloudfront_distribution.storefront.hosted_zone_id
    evaluate_target_health = false
  }
}
