# Configure the IAM identity for the KingdomGoods private CI runner.
data "aws_caller_identity" "ci_runner" {}

locals {
  ci_runner_name        = "kingdomgoods-dev-ci-runner"
  ci_runner_account_id  = data.aws_caller_identity.ci_runner.account_id
  ci_runner_project_arn = "arn:aws:codebuild:us-west-2:${local.ci_runner_account_id}:project/${local.ci_runner_name}"
}

resource "aws_iam_role" "ci_runner" {
  name = local.ci_runner_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "codebuild.amazonaws.com" }
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = local.ci_runner_account_id
          "aws:SourceArn"     = local.ci_runner_project_arn
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "ci_runner" {
  name = "kingdomgoods-dev-ci-runner"
  role = aws_iam_role.ci_runner.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ConnectToGitHub"
        Effect = "Allow"
        Action = [
          "codeconnections:GetConnection",
          "codeconnections:GetConnectionToken",
          "codeconnections:UseConnection",
        ]
        Resource = var.github_connection_arn
      },
      {
        Sid      = "WriteBuildLogs"
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "${aws_cloudwatch_log_group.ci_runner.arn}:log-stream:*"
      },
      {
        Sid    = "ManageBuildNetworkInterfaces"
        Effect = "Allow"
        Action = [
          "ec2:CreateNetworkInterface",
          "ec2:DeleteNetworkInterface",
          "ec2:DescribeDhcpOptions",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeVpcs",
        ]
        Resource = "*"
      },
      {
        Sid      = "AllowCodeBuildToUseInterfacesInDevSubnets"
        Effect   = "Allow"
        Action   = "ec2:CreateNetworkInterfacePermission"
        Resource = "arn:aws:ec2:us-west-2:${local.ci_runner_account_id}:network-interface/*"
        Condition = {
          StringEquals = {
            "ec2:AuthorizedService" = "codebuild.amazonaws.com"
          }
          ArnEquals = {
            "ec2:Subnet" = [
              for subnet_id in local.private_application_subnet_ids :
              "arn:aws:ec2:us-west-2:${local.ci_runner_account_id}:subnet/${subnet_id}"
            ]
          }
        }
      },
      {
        Sid      = "ReadDevClusterEndpoint"
        Effect   = "Allow"
        Action   = "eks:DescribeCluster"
        Resource = aws_eks_cluster.dev.arn
      },
    ]
  })
}