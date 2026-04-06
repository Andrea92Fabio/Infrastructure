# Module _custodian-iam-assume-role_

# Overview

IAM role to be assumed by a central automation principal (e.g., an Azure Pipeline’s AWS role)
that deploys Cloud Custodian Lambda functions and events.
The principal belongs to the central account and assumes this role in the target account.

# Interface

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0.8 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.16 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.81.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_label"></a> [label](#module\_label) | ../label | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_iam_role.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Create the role if set to `true` | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment tag: dev, qa or prod | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Base name for the role | `string` | `"cloud-custodian"` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Namespace or project tag | `string` | n/a | yes |
| <a name="input_pass_roles"></a> [pass\_roles](#input\_pass\_roles) | ARNs of the IAM roles to be passed (see `iam:PassRole`) | `list(string)` | n/a | yes |
| <a name="input_permissions_boundary"></a> [permissions\_boundary](#input\_permissions\_boundary) | ARN of the policy boundary | `string` | `null` | no |
| <a name="input_principal_role_arn"></a> [principal\_role\_arn](#input\_principal\_role\_arn) | ARN of the IAM role in the central account that will assume the Cloud Custodian role | `string` | n/a | yes |
| <a name="input_tenant"></a> [tenant](#input\_tenant) | ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the created role |
| <a name="output_role_base_name"></a> [role\_base\_name](#output\_role\_base\_name) | Base name of the created role |
| <a name="output_role_name"></a> [role\_name](#output\_role\_name) | Full name of the created role |
| <a name="output_role_unique_id"></a> [role\_unique\_id](#output\_role\_unique\_id) | Unique ID of the created role |
<!-- END_TF_DOCS -->
