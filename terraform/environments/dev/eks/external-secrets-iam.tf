# Give the dev External Secrets controller read access to one test secret.
locals {
  external_secrets_namespace       = "external-secrets"
  external_secrets_service_account = "external-secrets"
}

resource "aws_iam_role" "external_secrets" {
  name = "kingdomgoods-dev-external-secrets"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Principal = { Service = "pods.eks.amazonaws.com" }
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-arn"            = aws_eks_cluster.dev.arn
          "aws:RequestTag/kubernetes-namespace"       = local.external_secrets_namespace
          "aws:RequestTag/kubernetes-service-account" = local.external_secrets_service_account
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "external_secrets" {
  name = "read-external-secrets-smoke"
  role = aws_iam_role.external_secrets.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:DescribeSecret",
        "secretsmanager:GetSecretValue",
      ]
      Resource = [
        "arn:aws:secretsmanager:us-west-2:941377138351:secret:kingdomgoods/dev/external-secrets-smoke-??????",
        "arn:aws:secretsmanager:us-west-2:941377138351:secret:kingdomgoods/dev/mysql-runtime-??????",
        "arn:aws:secretsmanager:us-west-2:941377138351:secret:kingdomgoods/dev/mysql-migration-??????",
      ]
    }]
  })
}

resource "aws_eks_pod_identity_association" "external_secrets" {
  cluster_name    = aws_eks_cluster.dev.name
  namespace       = local.external_secrets_namespace
  service_account = local.external_secrets_service_account
  role_arn        = aws_iam_role.external_secrets.arn

  depends_on = [aws_iam_role_policy.external_secrets]
}