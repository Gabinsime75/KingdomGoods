# Configure Cognito managed login for the KingdomGoods dev storefront.
resource "aws_cognito_user_pool" "dev" {
  name                     = "kingdomgoods-dev"
  user_pool_tier           = "ESSENTIALS"
  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  username_configuration {
    case_sensitive = false
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}

resource "aws_cognito_user_pool_client" "storefront" {
  name         = "kingdomgoods-dev-storefront"
  user_pool_id = aws_cognito_user_pool.dev.id

  generate_secret                      = false
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email"]
  supported_identity_providers         = ["COGNITO"]
  explicit_auth_flows                  = ["ALLOW_REFRESH_TOKEN_AUTH"]
  prevent_user_existence_errors        = "ENABLED"
  enable_token_revocation              = true

  callback_urls = [
    "http://localhost:3000/auth/callback",
    "https://dev.kingdomgoods.store/auth/callback",
  ]

  logout_urls = [
    "http://localhost:3000/",
    "https://dev.kingdomgoods.store/",
  ]
}

resource "aws_cognito_user_pool_domain" "dev" {
  domain                = "kingdomgoods-dev-941377138351"
  user_pool_id          = aws_cognito_user_pool.dev.id
  managed_login_version = 2
}

resource "aws_cognito_managed_login_branding" "storefront" {
  user_pool_id                = aws_cognito_user_pool.dev.id
  client_id                   = aws_cognito_user_pool_client.storefront.id
  use_cognito_provided_values = true
}

resource "aws_cognito_user_group" "storefront_admins" {
  name         = "storefront-admins"
  user_pool_id = aws_cognito_user_pool.dev.id
  description  = "Can manage the KingdomGoods storefront catalog."
}

output "user_pool_id" {
  value = aws_cognito_user_pool.dev.id
}

output "storefront_client_id" {
  value = aws_cognito_user_pool_client.storefront.id
}

output "issuer_url" {
  value = "https://${aws_cognito_user_pool.dev.endpoint}"
}

output "managed_login_url" {
  value = "https://${aws_cognito_user_pool_domain.dev.domain}.auth.us-west-2.amazoncognito.com"
}