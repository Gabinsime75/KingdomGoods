# Run the KingdomGoods GitHub Actions connectivity job inside the dev VPC.
resource "aws_cloudwatch_log_group" "ci_runner" {
  name              = "/aws/codebuild/${local.ci_runner_name}"
  retention_in_days = 14
}

resource "aws_codebuild_project" "ci_runner" {
  name                   = local.ci_runner_name
  description            = "Private GitHub Actions runner for the dev EKS connectivity check"
  service_role           = aws_iam_role.ci_runner.arn
  build_timeout          = 10
  concurrent_build_limit = 1

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    type                        = "LINUX_CONTAINER"
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
    image_pull_credentials_type = "CODEBUILD"
  }

  source {
    type     = "GITHUB"
    location = "https://github.com/Gabinsime75/KingdomGoods.git"

    auth {
      type     = "CODECONNECTIONS"
      resource = var.github_connection_arn
    }
  }

  vpc_config {
    vpc_id             = local.vpc_id
    subnets            = local.private_application_subnet_ids
    security_group_ids = [aws_security_group.ci_runner.id]
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.ci_runner.name
      status     = "ENABLED"
    }
  }

  depends_on = [aws_iam_role_policy.ci_runner]
}