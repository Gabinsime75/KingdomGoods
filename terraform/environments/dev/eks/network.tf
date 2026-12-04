# Read the dev network state and locate the private operator host security group.
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = var.tfstate_bucket_name
    region = "us-west-2"
    key    = "dev/network/terraform.tfstate"
  }
}

locals {
  vpc_id                         = data.terraform_remote_state.network.outputs.vpc_id
  private_application_subnet_ids = data.terraform_remote_state.network.outputs.private_application_subnet_ids
}

data "aws_security_group" "operator_host" {
  filter {
    name   = "group-name"
    values = ["kingdomgoods-dev-operator-host"]
  }

  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }
}