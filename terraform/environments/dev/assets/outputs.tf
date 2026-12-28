output "bucket_name" {
  description = "Private dev storefront asset bucket."
  value       = aws_s3_bucket.storefront_assets.id
}

output "bucket_regional_domain_name" {
  description = "Regional S3 endpoint for the future CloudFront origin."
  value       = aws_s3_bucket.storefront_assets.bucket_regional_domain_name
}

output "product_asset_prefix" {
  description = "S3 key prefix used for product photos."
  value       = "product-images/"
}
