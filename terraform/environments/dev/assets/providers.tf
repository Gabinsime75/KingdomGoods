provider "aws" {
  region              = "us-west-2"
  allowed_account_ids = ["941377138351"]

  default_tags {
    tags = {
      Environment = "dev"
      ManagedBy   = "Terraform"
      Project     = "KingdomGoods"
    }
  }
}
