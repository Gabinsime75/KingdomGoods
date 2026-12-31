provider "aws" {
  region              = "us-west-2"
  allowed_account_ids = ["941377138351"]
}

provider "aws" {
  alias               = "edge"
  region              = "us-east-1"
  allowed_account_ids = ["941377138351"]
}

provider "aws" {
  alias               = "management"
  region              = "us-east-1"
  profile             = "kingdomgoods-management"
  allowed_account_ids = ["303319466234"]
}
