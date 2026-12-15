# Every input, with the tenant uuid from a variable and every output exported
# for the Vulnesis console's AWS integration. Outside this repository, use
# source = "git::https://github.com/Vulnesis/terraform-vulnesis-aws-onboarding.git?ref=v2.0.0".

provider "aws" {
  region = "eu-west-1"
}

module "vulnesis_onboarding" {
  source = "../.."

  external_id     = var.vulnesis_tenant_uuid
  timeout_minutes = 45

  tags = {
    Owner       = "security-platform"
    CostCentre  = "sec-1234"
    Environment = "production"
  }
}
