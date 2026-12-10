# Request and validate the dev CloudFront viewer certificate.
resource "aws_acm_certificate" "dev_viewer" {
  provider = aws.dev_use1

  domain_name       = "dev.kingdomgoods.store"
  validation_method = "DNS"
  key_algorithm     = "RSA_2048"

  options {
    export = "DISABLED"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Publish the validation CNAME in the management account's public hosted zone.
locals {
  dev_viewer_validation = one(aws_acm_certificate.dev_viewer.domain_validation_options)
}

resource "aws_route53_record" "dev_viewer_validation" {
  provider = aws.management

  zone_id = aws_route53_zone.public.zone_id
  name    = local.dev_viewer_validation.resource_record_name
  type    = "CNAME"
  ttl     = 300
  records = [local.dev_viewer_validation.resource_record_value]
}

# Wait for ACM to issue the certificate in dev us-east-1.
resource "aws_acm_certificate_validation" "dev_viewer" {
  provider = aws.dev_use1

  certificate_arn         = aws_acm_certificate.dev_viewer.arn
  validation_record_fqdns = [aws_route53_record.dev_viewer_validation.fqdn]
}