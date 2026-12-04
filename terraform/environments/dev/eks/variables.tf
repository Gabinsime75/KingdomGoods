# Define the state bucket used to look up the dev network outputs.
variable "tfstate_bucket_name" {
  description = "Name of the S3 bucket holding the KingdomGoods dev Terraform state."
  type        = string
}

# Identify the dev operator role authorized to administer the cluster.
variable "operator_role_arn" {
  description = "IAM role ARN for the KingdomGoods dev EKS administrator."
  type        = string
}

# Identify the GitHub App connection for this CodeBuild project.
variable "github_connection_arn" {
  description = "ARN of the available KingdomGoods dev GitHub connection."
  type        = string
}

# Identify the GitHub account allowed to trigger the private runner.
variable "github_runner_actor_id" {
  description = "Numeric GitHub account ID authorized to queue the private CI job."
  type        = string

  validation {
    condition     = can(regex("^[0-9]+$", var.github_runner_actor_id))
    error_message = "Enter the numeric GitHub account ID."
  }
}