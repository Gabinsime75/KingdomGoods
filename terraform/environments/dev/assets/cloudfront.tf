locals {
  product_asset_prefix = "product-images/"
  storefront_origin_id = "kingdomgoods-dev-assets"
}

resource "aws_cloudfront_origin_access_control" "storefront_assets" {
  name                              = "kingdomgoods-dev-assets"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "storefront_assets" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "KingdomGoods dev product photos"
  price_class     = "PriceClass_100"

  origin {
    domain_name              = aws_s3_bucket.storefront_assets.bucket_regional_domain_name
    origin_id                = local.storefront_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.storefront_assets.id
  }

  default_cache_behavior {
    target_origin_id       = local.storefront_origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # AWS-managed CachingOptimized policy.
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
