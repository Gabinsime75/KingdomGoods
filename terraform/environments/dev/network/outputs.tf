# Expose the dev VPC and private application subnets for the EKS stack.

output "vpc_id" {
  description = "ID of the KingdomGoods dev VPC."
  value       = aws_vpc.dev.id
}

output "private_application_subnet_ids" {
  description = "IDs of the dev private application subnets used by EKS."
  value       = [for subnet in values(aws_subnet.application) : subnet.id]
}

# Expose the private data subnets for the dev RDS DB subnet group.
output "private_data_subnet_ids" {
  description = "IDs of the private data subnets in the dev VPC, ordered by Availability Zone ID."
  value       = [for az_id in sort(keys(aws_subnet.data)) : aws_subnet.data[az_id].id]
}