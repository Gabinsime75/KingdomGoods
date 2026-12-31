resource "aws_s3_bucket" "storefront_assets" {
  bucket        = "kingdomgoods-dev-assets-941377138351-us-west-2"
  force_destroy = false
}

resource "aws_s3_bucket_ownership_controls" "storefront_assets" {
  bucket = aws_s3_bucket.storefront_assets.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "storefront_assets" {
  bucket                  = aws_s3_bucket.storefront_assets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "storefront_assets" {
  bucket = aws_s3_bucket.storefront_assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "storefront_assets" {
  bucket = aws_s3_bucket.storefront_assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_policy" "storefront_assets" {
  bucket = aws_s3_bucket.storefront_assets.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.storefront_assets.arn,
          "${aws_s3_bucket.storefront_assets.arn}/*",
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport"       = "false"
            "aws:PrincipalIsAWSService" = "false"
          }
        }
      },
      {
        Sid    = "AllowCloudFrontProductImageRead"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.storefront_assets.arn}/${local.product_asset_prefix}*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.storefront_assets.arn
          }
        }
      },
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.storefront_assets]
}
