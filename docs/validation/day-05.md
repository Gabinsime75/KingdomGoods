# Day 5 — Dev platform services and governance

**Status:** Complete  
**Environment:** `kingdomgoods-dev`, `us-west-2`

| Check | Result |
| --- | --- |
| Amazon ECR | Frontend and backend repositories verified as immutable and scan-on-push. The scoped GitHub Actions publisher role was provisioned. |
| AWS Load Balancer Controller | A test Ingress created an internal ALB with a healthy pod target. The test ALB and namespace were removed. |
| External Secrets Operator | A disposable Secrets Manager entry synced to a Kubernetes Secret. The value stayed out of command output. Test resources were cleaned up. |
| Metrics-server | `kubectl top` returned CPU and memory metrics for both nodes and the system pods. |
| Argo CD | The scoped dev Application reported `Synced` and `Healthy`. Argo CD created the ConfigMap from `main`. The test Application and ConfigMap were removed. |
| GuardDuty | Foundational detection and EKS audit-log protection were enabled. Initial findings count was zero. |
| AWS Config | The recorder was active for seven resource types, and snapshot delivery to private S3 succeeded. Config and S3 retention were set to 30 days. |
| Security Hub CSPM | The regional hub was active with zero initial findings. This baseline covers findings aggregation. Posture standards remain deferred. |
| Terraform | The final governance plan reported no changes. |

Platform ownership is recorded in [KingdomGoods dev platform ownership](../architecture/platform-ownership.md).
End-to-end ECR image publishing will be verified when the application publishing workflow is wired up.