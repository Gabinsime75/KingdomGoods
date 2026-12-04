# Route only the intended GitHub Actions job to the private CodeBuild runner.
resource "aws_codebuild_webhook" "ci_runner" {
  project_name = aws_codebuild_project.ci_runner.name
  build_type   = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }

    filter {
      type    = "WORKFLOW_NAME"
      pattern = "^Dev EKS private connectivity$"
    }

    filter {
      type    = "ACTOR_ACCOUNT_ID"
      pattern = "^${var.github_runner_actor_id}$"
    }
  }
}