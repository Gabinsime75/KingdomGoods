locals {
  viewer_hostname = "dev.kingdomgoods.store"
  origin_hostname = "dev-origin.kingdomgoods.store"
  origin_id       = "dev-storefront-alb"
}

data "aws_lb" "origin" {
  name = "kingdomgoods-dev-origin"

  lifecycle {
    postcondition {
      condition     = self.internal && self.load_balancer_type == "application"
      error_message = "The dev origin must be an internal Application Load Balancer."
    }
  }
}

data "aws_acm_certificate" "viewer" {
  provider = aws.edge
  domain   = local.viewer_hostname
  statuses = ["ISSUED"]
}

resource "aws_cloudfront_vpc_origin" "storefront" {
  vpc_origin_endpoint_config {
    name                   = "kingdomgoods-dev-storefront"
    arn                    = data.aws_lb.origin.arn
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "https-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }
}

resource "aws_cloudfront_distribution" "storefront" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "KingdomGoods dev HTTPS storefront"
  aliases         = [local.viewer_hostname]
  price_class     = "PriceClass_100"
  web_acl_id      = aws_wafv2_web_acl.storefront.arn

  origin {
    domain_name = trimsuffix(aws_route53_record.origin.fqdn, ".")
    origin_id   = local.origin_id

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.storefront.id
    }
  }

  default_cache_behavior {
    target_origin_id       = local.origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # AWS-managed CachingDisabled and AllViewerExceptHostHeader.
    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    origin_request_policy_id = "b689b0a8-53d0-40ab-baf2-68738e2966ac"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = data.aws_acm_certificate.viewer.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

output "cloudfront_domain_name" {
  description = "Distribution hostname for pre-DNS HTTPS validation."
  value       = aws_cloudfront_distribution.storefront.domain_name
}

output "cloudfront_distribution_id" {
  description = "Dev storefront distribution ID."
  value       = aws_cloudfront_distribution.storefront.id
}

output "cloudfront_vpc_origin_id" {
  description = "CloudFront VPC origin ID for the dev storefront."
  value       = aws_cloudfront_vpc_origin.storefront.id
}
