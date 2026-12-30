# aws-tag-policies

Terraform for the AWS Organizations tag policy that standardises our tags. All keys and values are lowercase.

| Tag | Allowed values | Example |
| --- | --- | --- |
| `organisation` | List in `tag-values.yaml` | `hungovercoders` |
| `domain` | List in `tag-values.yaml` | `placeholder-domain-1` |
| `team` | List in `tag-values.yaml` | `placeholder-team-1` |
| `service` | Lowercase letters, digits and hyphens | `payments-api` |
| `repo` | Lowercase URL starting with a listed prefix | `https://github.com/hungovercoders/payments` |

To change what is allowed, edit [tag-values.yaml](tag-values.yaml). `domain` and `team` hold placeholders for now.

## Apply the policy

You need Terraform 1.9 or later, and credentials for the organization's management account or a delegated
administrator for tag policies. A standalone account can't have tag policies.

1. Turn on tag policies, once per organization:

   ```bash
   ROOT_ID=$(aws organizations list-roots --query 'Roots[0].Id' --output text)
   aws organizations enable-policy-type --root-id "$ROOT_ID" --policy-type TAG_POLICY
   ```

2. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `target_id` to the account to govern.
3. Apply:

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

State is stored locally until you add a [backend](https://developer.hashicorp.com/terraform/language/backend).

## Tag resources

Other Terraform repos can use the `tags` module, which fails the plan if a value isn't allowed:

```hcl
module "tags" {
  source = "git::https://github.com/dataGriff/aws-tag-policies.git//modules/tags?ref=main"

  organisation = "hungovercoders"
  domain       = "placeholder-domain-1"
  team         = "placeholder-team-1"
  service      = "payments-api"
  repo         = "https://github.com/hungovercoders/payments"
}

provider "aws" {
  default_tags {
    tags = module.tags.tags
  }
}
```

## What is checked where

| Check | Tag policy | `tags` module |
| --- | --- | --- |
| Lowercase keys | Yes | Yes |
| `organisation`, `domain` and `team` are in the lists | Yes | Yes |
| `repo` starts with a listed prefix | Yes | Yes |
| `service` and the rest of `repo` are lowercase | No, tag policies have no pattern matching beyond `*` | Yes |
| All five tags are present | No, untagged resources are not reported | Yes |

Blocking resources that have missing tags needs a service control policy, which this repo doesn't include.

## Turning on enforcement

The policy only reports noncompliant tags by default. To block them, list resource types in `terraform.tfvars`:

```hcl
enforced_for = ["s3:bucket", "ec2:instance"]
```

Replace the placeholders and check the compliance report first: enforcement rejects any tagging request on those
resource types that uses a value outside the lists.

## Test

The tests use a mocked AWS provider, so they need no credentials:

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test
```
