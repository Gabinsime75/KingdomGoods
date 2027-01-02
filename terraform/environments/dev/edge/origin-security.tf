data "aws_vpc" "origin" {
  id = data.aws_lb.origin.vpc_id
}

data "aws_security_group" "cloudfront_vpc_origin" {
  name   = "CloudFront-VPCOrigins-Service-SG"
  vpc_id = data.aws_lb.origin.vpc_id
}

resource "aws_security_group" "origin" {
  name        = "kingdomgoods-dev-cloudfront-origin"
  description = "Dev ALB HTTPS ingress from the CloudFront VPC origin"
  vpc_id      = data.aws_lb.origin.vpc_id

  tags = {
    Name = "kingdomgoods-dev-cloudfront-origin"
  }
}

resource "aws_vpc_security_group_ingress_rule" "cloudfront_https" {
  security_group_id            = aws_security_group.origin.id
  referenced_security_group_id = data.aws_security_group.cloudfront_vpc_origin.id
  description                  = "HTTPS from the CloudFront service-managed security group"
  ip_protocol                  = "tcp"
  from_port                    = 443
  to_port                      = 443
}

resource "aws_vpc_security_group_egress_rule" "application_targets" {
  for_each = {
    frontend = 80
    backend  = 8080
  }

  security_group_id = aws_security_group.origin.id
  description       = "HTTP to the ${each.key} targets and health probes"
  cidr_ipv4         = data.aws_vpc.origin.cidr_block
  ip_protocol       = "tcp"
  from_port         = each.value
  to_port           = each.value
}

output "origin_security_group_id" {
  description = "Security group for the dev ALB's CloudFront-only HTTPS listener."
  value       = aws_security_group.origin.id
}
