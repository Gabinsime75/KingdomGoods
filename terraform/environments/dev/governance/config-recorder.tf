# Record configuration changes for selected KingdomGoods dev resources.
resource "aws_iam_service_linked_role" "config" {
  aws_service_name = "config.amazonaws.com"
}

resource "aws_config_configuration_recorder" "dev" {
  name     = "kingdomgoods-dev"
  role_arn = aws_iam_service_linked_role.config.arn

  recording_group {
    all_supported = false

    resource_types = [
      "AWS::EC2::SecurityGroup",
      "AWS::EC2::Subnet",
      "AWS::EC2::VPC",
      "AWS::ECR::Repository",
      "AWS::EKS::Cluster",
      "AWS::ElasticLoadBalancingV2::LoadBalancer",
      "AWS::S3::Bucket",
    ]

    recording_strategy {
      use_only = "INCLUSION_BY_RESOURCE_TYPES"
    }
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }
}

resource "aws_config_delivery_channel" "dev" {
  name           = "kingdomgoods-dev"
  s3_bucket_name = aws_s3_bucket.config.bucket

  depends_on = [
    aws_config_configuration_recorder.dev,
    aws_s3_bucket_policy.config,
    aws_s3_bucket_public_access_block.config,
  ]
}

resource "aws_config_retention_configuration" "dev" {
  retention_period_in_days = 30
}

resource "aws_config_configuration_recorder_status" "dev" {
  name       = aws_config_configuration_recorder.dev.name
  is_enabled = true

  depends_on = [
    aws_config_delivery_channel.dev,
    aws_config_retention_configuration.dev,
  ]
}