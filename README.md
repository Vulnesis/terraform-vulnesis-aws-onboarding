# terraform-vulnesis-aws-onboarding

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/Vulnesis/terraform-vulnesis-aws-onboarding)

Connects an AWS account to Vulnesis. It deploys the same `vulnesis-security-bootstrap` CloudFormation stack the Vulnesis console deploys. The stack holds three things:

- `vulnesis-cloudtrail-<account id>`: the CloudTrail log bucket. It is private and encrypted, refuses plaintext access, and only this account's Vulnesis trail can write to it.
- `VulnesisSecurityAuditor`: the role Vulnesis assumes.
- The IAM OIDC provider for `https://sts.vulnes.is`, the issuer the role trusts.

Vulnesis has no AWS account of its own. It reaches the role with `sts:AssumeRoleWithWebIdentity`, presenting a short-lived token from `https://sts.vulnes.is`. The role accepts a token only when its subject is your tenant uuid, which is the value of `external_id`. A third party who learns the role ARN still cannot use it.

Vulnesis then uses the role to deploy the `vulnesis-security-pipeline` stack: the trail, the EventBridge rule, the queue and the Vulnesis probe. The role's policy covers only those two stacks and the resources they declare.

## Usage

```hcl
module "vulnesis_onboarding" {
  source = "git::https://github.com/Vulnesis/terraform-vulnesis-aws-onboarding.git?ref=v2.0.0"

  external_id = "<your Vulnesis tenant uuid>"
}

output "auditor_role_arn" {
  value = module.vulnesis_onboarding.auditor_role_arn
}
```

The module is not on a registry yet. Once it is published, its address will be `Vulnesis/aws-onboarding/vulnesis`.

Apply it with credentials that can create IAM roles, such as an IAM Identity Center administrator. Then connect the account in the Vulnesis console's AWS integration. The console finds the stack by name, reads the role from its outputs, deploys the pipeline stack and verifies log delivery.

One account has one bootstrap stack. Deploy it in the region the trail should log from. The stack name is fixed, because the console and the role's policy both refer to it. An account can hold only one IAM OIDC provider for `https://sts.vulnes.is`, so the stack fails if one already exists outside it.

- [examples/minimal](examples/minimal): the required input only.
- [examples/complete](examples/complete): every input and output.

## Upgrading from 1.x

Version 2.0.0 renames every resource from `vulnetix` to `vulnesis`, drops the `vulnetix_account_id` and `trust_mode` inputs, and trusts only the OIDC issuer. CloudFormation cannot rename a stack, so an account on 1.x moves like this:

1. Delete the `vulnetix-security-pipeline` stack.
2. Empty the `vulnetix-cloudtrail-<account id>` bucket.
3. Run `terraform destroy` on the 1.x module.
4. Apply 2.0.0 and reconnect the account in the console.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `external_id` | Your Vulnesis tenant (organisation) uuid. The role accepts only an `sts.vulnes.is` token whose subject is this value. | `string` | n/a | yes |
| `tags` | Tags for the stack. CloudFormation copies them onto every resource it creates. `ManagedBy = "terraform"` is always added. | `map(string)` | `{}` | no |
| `timeout_minutes` | How long to wait for the stack to create, update or delete. | `number` | `30` | no |

## Outputs

| Name | Description |
|------|-------------|
| `auditor_role_arn` | The `VulnesisSecurityAuditor` role. |
| `log_bucket_name` | The bucket CloudTrail delivers into and the probe bundle is staged in. |
| `external_id` | The token subject the role requires: your tenant uuid. |
| `stack_id` | The bootstrap stack's id. |

## Requirements

| Name | Version |
|------|---------|
| terraform or OpenTofu | >= 1.5.0 |
| hashicorp/aws | >= 5.0 |

## The template

`templates/aws-bootstrap.yaml` is a copy of the template the Vulnesis console deploys, so a stack made here and one made from the console are the same stack. `scripts/sync-template.sh` refreshes the copy from Vulnesis's source, and the first lines of the file name the revision it came from. Do not edit the copy.

## Removing it

`terraform destroy` deletes the stack. Remove the pipeline stack first, because it is deployed with the role this stack holds. Remove it from the Vulnesis console or with `aws cloudformation delete-stack --stack-name vulnesis-security-pipeline`. CloudFormation cannot delete the log bucket while it holds objects, so empty it first.

## Development

CI runs `terraform fmt -check`, `terraform validate` and `tflint` (with the AWS ruleset) on the module and both examples.

## License

[MPL-2.0](LICENSE)
