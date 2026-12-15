# Read the private data subnets from the dev network state.
variable "tfstate_bucket_name" {
  description = "Name of the S3 bucket holding the KingdomGoods dev Terraform state."
  type        = string
}

data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = var.tfstate_bucket_name
    key    = "dev/network/terraform.tfstate"
    region = "us-west-2"
  }
}

resource "aws_db_subnet_group" "dev" {
  name        = "kingdomgoods-dev-mysql"
  description = "Private data subnets for KingdomGoods dev MySQL"
  subnet_ids  = data.terraform_remote_state.network.outputs.private_data_subnet_ids
}