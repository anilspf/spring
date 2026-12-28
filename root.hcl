locals {
  aws_region      = "us-west-2"
  environment     = "dev"
  account         = "loans"
  resource_prefix = "st-${local.account}-${local.environment}"

  module_source = {
    base_url = "git::https://github.com/canadadrives/spring-terraform-common-modules.git"
    refs = {
      rds             = "rds-v1.0.0"
      dynamodb        = "dynamodb-v1.0.0"
      secrets_manager = "secret-manager-v1.0.0"
      ssm_parameter   = "ssm-parameter-v1.0.0"
    }
  }

  common_tags = {
    Account     = local.account
    Environment = local.environment
    ManagedBy   = "terragrunt"
    bus_svc     = "loans"
    Owner       = "platform"
    Team        = "crm"
  }

  # ── Application config (env-specific) ─────────────────────────────────────
  lambda_artifacts_bucket = "st-loans-dev-lambda-artifacts"
  enable_schedules        = true
  slack_channel           = "#loans-dev-alerts"
  comm_api_url            = "" # populated when communications service is configured
}

remote_state {
  backend = "s3"
  config = {
    bucket       = "st-loans-dev-terraform-state-s3"
    key          = "${local.environment}/${path_relative_to_include()}/terraform.tfstate"
    region       = local.aws_region
    encrypt      = true
    use_lockfile = true
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region = "${local.aws_region}"
}
EOF
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  backend "s3" {}
}
EOF
}
