# Only the required input: your Vulnesis tenant uuid. Outside this repository, use
# source = "git::https://github.com/Vulnesis/terraform-vulnesis-aws-onboarding.git?ref=v2.0.0".

provider "aws" {
  region = "us-east-1"
}

module "vulnesis_onboarding" {
  source = "../.."

  external_id = "6f1c2d3e-4a5b-4c6d-8e7f-90a1b2c3d4e5"
}
