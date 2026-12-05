# Grant the dev AWS Load Balancer Controller permissions through EKS Pod Identity.
locals {
  load_balancer_controller_service_account = "aws-load-balancer-controller"
}

resource "aws_iam_policy" "load_balancer_controller" {
  name        = "kingdomgoods-dev-aws-load-balancer-controller"
  description = "AWS API permissions for the KingdomGoods dev load balancer controller"
  policy      = file("${path.module}/policies/aws-load-balancer-controller-v3.6.3.json")
}

resource "aws_iam_role" "load_balancer_controller" {
  name = "kingdomgoods-dev-aws-load-balancer-controller"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = ["sts:AssumeRole", "sts:TagSession"]
      Principal = { Service = "pods.eks.amazonaws.com" }
      Condition = {
        StringEquals = {
          "aws:RequestTag/eks-cluster-arn"            = aws_eks_cluster.dev.arn
          "aws:RequestTag/kubernetes-namespace"       = "kube-system"
          "aws:RequestTag/kubernetes-service-account" = local.load_balancer_controller_service_account
        }
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  role       = aws_iam_role.load_balancer_controller.name
  policy_arn = aws_iam_policy.load_balancer_controller.arn
}

resource "aws_eks_pod_identity_association" "load_balancer_controller" {
  cluster_name    = aws_eks_cluster.dev.name
  namespace       = "kube-system"
  service_account = local.load_balancer_controller_service_account
  role_arn        = aws_iam_role.load_balancer_controller.arn

  depends_on = [aws_iam_role_policy_attachment.load_balancer_controller]
}