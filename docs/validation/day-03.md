# Day 3 — Dev network and private operator access

## Verified results

| Area | Evidence |
|---|---|
| Terraform network apply | Created 32 resources in dev `us-west-2`, with zero changes or destroys. The stack uses `dev/network/terraform.tfstate` in the dev S3 backend. |
| VPC and subnets | Created the `10.40.0.0/16` VPC with nine subnets across `us-west-2a`, `us-west-2b`, and `us-west-2c`. Each AZ has one public, one private application, and one private data subnet. |
| Public routing | The live route table showed three subnet associations and an active `0.0.0.0/0` route to the internet gateway. |
| Application routing | The live route table showed three subnet associations, an active default route to the shared NAT gateway, and an active route through the S3 gateway endpoint. |
| Data routing | The live route table showed three subnet associations and only the VPC-local route. |
| VPC Flow Logs | AWS reported `ACTIVE` and delivery `SUCCESS` for `/kingdomgoods/dev/vpc-flow-logs`. The log group retains accepted and rejected traffic records for 14 days. |
| Private bastion | Terraform added six resources with zero changes or destroys. The Amazon Linux 2023 instance uses IMDSv2 and encrypted root storage. It sits in a private application subnet with no public IPv4 address or inbound security group rules. |
| Operator access | Systems Manager reported the bastion as `Online`. A Session Manager shell opened successfully from Windows PowerShell using the `kingdomgoods-dev` SSO profile and the Session Manager plugin. |

## Cost impact

Dev uses one NAT gateway in `us-west-2a`. All three application subnets depend on that AZ for outbound internet access. Track NAT, EC2, EBS, and CloudWatch Logs charges against the shared $300 monthly project budget.

## Day 4 handoff

- Provision dev EKS with a private Kubernetes API endpoint.
- Configure EKS access for the intended operator IAM identity, then verify `kubectl` access from the bastion.
- Validate the private connectivity path for any CI job that needs to call the Kubernetes API.