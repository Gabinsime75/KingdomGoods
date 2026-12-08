# KingdomGoods dev platform ownership

| Owner | Manages |
| --- | --- |
| Terraform | AWS infrastructure, IAM and Pod Identity associations, and EKS add-ons managed through the EKS API, including metrics-server. |
| Helm | The Argo CD, AWS Load Balancer Controller, and External Secrets Operator releases. Dev values are stored under `platform/helm/`. |
| Platform operator | The Argo CD AppProjects and dev application namespace defined in `platform/argocd/dev/bootstrap.yaml`. |
| Argo CD | Application manifests from `Gabinsime75/KingdomGoods` deployed through the `kingdomgoods-dev` AppProject. |
| AWS Load Balancer Controller | Load balancers, listeners, and target groups reconciled from Kubernetes Ingress resources. |
| External Secrets Operator | Kubernetes Secrets generated from ExternalSecret resources. AWS Secrets Manager holds the source values. |
| GitHub Actions | Application CI and image publishing to ECR. |

The dev Argo CD bootstrap uses Helm chart `10.20.4` from
`https://argoproj.github.io/argo-helm`. Its server uses a ClusterIP service.
The `kingdomgoods-dev` project permits the KingdomGoods GitHub repository and
the `kingdomgoods-dev` namespace. The built-in `default` project has no
allowed sources or destinations.