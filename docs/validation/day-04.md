# Day 4 — Private dev EKS baseline

**Status:** Complete  
**Environment:** `kingdomgoods-dev`, `us-west-2`  
**Cluster:** `kingdomgoods-dev-eks`, Kubernetes `1.35`

## Deployment

- Terraform applied 17 EKS resources and 8 CI runner resources across two applies, with zero changes or destroys.
- The cluster uses a private Kubernetes API endpoint and a managed Amazon Linux 2023 system node group in the private application subnets.
- EKS control-plane logging, an explicit operator access entry, and four managed add-ons are configured.

## Validation evidence

| Check | Result |
| --- | --- |
| Operator access | Dev SSO identity reached EKS through the Session Manager bastion |
| Managed nodes | 2 of 2 nodes Ready |
| CoreDNS | 2 of 2 replicas available |
| VPC CNI, kube-proxy, and Pod Identity Agent | Each ready on both nodes |
| Workload image and DNS | Disposable BusyBox pod started, resolved `kubernetes.default.svc.cluster.local`, and was deleted |
| Kubernetes authorization | An impersonated unprivileged user was denied permission to create deployments |
| Private CI connectivity | GitHub Actions ran on CodeBuild in the dev VPC. The private EKS API returned HTTP 401 over verified TLS, confirming reachability and denial of an unauthenticated request |