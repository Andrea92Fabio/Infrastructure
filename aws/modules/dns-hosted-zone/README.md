# Module _dns-hosted-zone_

# Overview

Route 53 DNS hosted zone.
For Public Zones only, query logging to CloudWatch is possible (default disabled), with or without KMS (default is with).

# Interface

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0.8 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 4.36 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 4.56.0 |
| <a name="provider_aws.us_east_1"></a> [aws.us\_east\_1](#provider\_aws.us\_east\_1) | 4.56.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_kms"></a> [kms](#module\_kms) | ../../modules/kms | n/a |
| <a name="module_label"></a> [label](#module\_label) | ../label | n/a |

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_cloudwatch_log_resource_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_resource_policy) | resource |
| [aws_route53_delegation_set.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_delegation_set) | resource |
| [aws_route53_query_log.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_query_log) | resource |
| [aws_route53_record.caa](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.domain_delegation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_zone.private_non_authoritative](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_zone.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_admin_principals"></a> [admin\_principals](#input\_admin\_principals) | A list of IAM principals that are granted access to administer the KMS key, only used if `create_kms_key` is `true` | `list(string)` | `[]` | no |
| <a name="input_authoritative_vpcs"></a> [authoritative\_vpcs](#input\_authoritative\_vpcs) | Only applicable for private DNS zones (when `public` is set to `false`).<br>If `true`, the list of associated `vpcs` is authoritative (enforced on application).<br>If `false`, additional VPCs can be later associated to the zone externally<br>(this is useful for cross-account DNS zone VPC association). Any changes to the<br>list of `vpcs` will be ignored after the initial application. | `bool` | `true` | no |
| <a name="input_ca_issuers"></a> [ca\_issuers](#input\_ca\_issuers) | A white list of Certification Authorities (CA) that are permitted to issue certificates for the domain or subdomain managed by the public hosted zone.<br>A special CA value of `";"` can be added to the list to prohibit any CA from issuing certificates.<br>Passing an empty list (`[]`) or `null` is equivalent to not creating any entries.<br>Optional if `create_caa_record` is set to `true`.<br>Ignored if `create_caa_record` is set to `false`. | `list(string)` | <pre>[<br>  "amazon.com"<br>]</pre> | no |
| <a name="input_ca_wildcard_issuers"></a> [ca\_wildcard\_issuers](#input\_ca\_wildcard\_issuers) | A white list of Certification Authorities (CA) that are permitted to issue wildcard certificates for the domain or subdomain managed by the public hosted zone.<br>A special CA value of `";"` can be added to the list to prohibit any CA from issuing wildcard certificates.<br>Passing an empty list (`[]`) or `null` is equivalent to not creating any entries.<br>Optional if `create_caa_record` is set to `true`.<br>Ignored if `create_caa_record` is set to `false`. | `list(string)` | <pre>[<br>  "amazon.com"<br>]</pre> | no |
| <a name="input_context"></a> [context](#input\_context) | Single object for setting entire label context at once.<br>See description of individual variables for details.<br>Leave string and numeric variables as `null` to use default value.<br>Individual variable settings (non-null) override settings in context object,<br>except for attributes, tags, and additional\_tag\_map, which are merged. | `any` | `null` | no |
| <a name="input_create_caa_record"></a> [create\_caa\_record](#input\_create\_caa\_record) | Create a Certification Authority Authorization (CAA) DNS record in the public hosted zone.<br>Optional if `public` is set to `true`.<br>Ignored if `public` is set to `false`. | `bool` | `false` | no |
| <a name="input_create_delegation_record"></a> [create\_delegation\_record](#input\_create\_delegation\_record) | Create an NS record for domain delegation in the parent hosted zone.<br>Optional if `public` is set to `true`.<br>Ignored if `public` is set to `false`. | `bool` | `false` | no |
| <a name="input_create_delegation_set"></a> [create\_delegation\_set](#input\_create\_delegation\_set) | Create a DNS Delegation Set.<br>Optional if `public` is set to `true`.<br>Ignored if `public` is set to `false`. | `bool` | `false` | no |
| <a name="input_create_kms_key"></a> [create\_kms\_key](#input\_create\_kms\_key) | Create the KMS key (in us-east-1) | `bool` | `true` | no |
| <a name="input_create_log_group"></a> [create\_log\_group](#input\_create\_log\_group) | Create the log group (in us-east-1) | `bool` | `true` | no |
| <a name="input_create_resource_policy"></a> [create\_resource\_policy](#input\_create\_resource\_policy) | Create the route53 resource policy (in `us-east-1`) | `bool` | `true` | no |
| <a name="input_delegation_set_caller_reference"></a> [delegation\_set\_caller\_reference](#input\_delegation\_set\_caller\_reference) | (Optional) This is a reference name used in Caller Reference (helpful for identifying single delegation set amongst others).<br>If null, the caller reference is set to the DNS domain. | `string` | `null` | no |
| <a name="input_delegation_set_id"></a> [delegation\_set\_id](#input\_delegation\_set\_id) | Use this DNS delegation set for the hosted zone instead of creating one.<br>The specified delegation set must belong to the same AWS account.<br>Optional if `public` is set to `true`.<br>Ignored if `public` is set to `false`. | `string` | `null` | no |
| <a name="input_description"></a> [description](#input\_description) | Description for the hosted zone | `string` | `null` | no |
| <a name="input_enable_query_log"></a> [enable\_query\_log](#input\_enable\_query\_log) | Enble Route53 Query Logging (Public Zones Only) | `bool` | `false` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Set to `false` to prevent the module from creating any resources | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment tag: dev, qa or prod | `string` | `null` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | (optional) KMS Key ARN, only used if `create_kms_key` is `false` | `string` | `null` | no |
| <a name="input_kms_key_name"></a> [kms\_key\_name](#input\_kms\_key\_name) | (optional) KMS Key Name, only used if `create_kms_key` is `true` | `string` | `"route53-query-logs"` | no |
| <a name="input_log_group_arn"></a> [log\_group\_arn](#input\_log\_group\_arn) | (optional) Log Group ARN (must be in `us-east-1`) | `string` | `null` | no |
| <a name="input_log_group_prefix"></a> [log\_group\_prefix](#input\_log\_group\_prefix) | Prefix to use for the log group name | `string` | `"/aws/route53"` | no |
| <a name="input_log_retention_in_days"></a> [log\_retention\_in\_days](#input\_log\_retention\_in\_days) | Log group retention period in days, `null` or `0` is forever, only used if `create_log_group` is `true` | `number` | `0` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the hosted zone for tagging purposes | `string` | n/a | yes |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | Namespace or project tag | `string` | `null` | no |
| <a name="input_parent_zone_id"></a> [parent\_zone\_id](#input\_parent\_zone\_id) | ID of the parent hosted zone for creating domain delegation records.<br>The parent zone must belong to the same AWS account, and the provided `zone_domain_name` for this zone must be a subdomain in the domain of the parent zone.<br>Required if `create_delegation_record` is set to `true`.<br>Ignored if `create_delegation_record` is set to `false`. | `string` | `null` | no |
| <a name="input_public"></a> [public](#input\_public) | If `true`, create an public hosted zone.<br>If `false`, create an private hosted zone within the specified VPC(s). | `bool` | `true` | no |
| <a name="input_resource_policy_name"></a> [resource\_policy\_name](#input\_resource\_policy\_name) | Name of the resource policy | `string` | `"route53"` | no |
| <a name="input_stage"></a> [stage](#input\_stage) | Stage, e.g. `prod`, `staging`, `dev`, OR `source`, `build`, `test`, `deploy`, `release` | `string` | `null` | no |
| <a name="input_tenant"></a> [tenant](#input\_tenant) | ID element (Rarely used, not included by default). A customer identifier, indicating who this instance of a resource is for | `string` | `null` | no |
| <a name="input_usage_principals"></a> [usage\_principals](#input\_usage\_principals) | A list of IAM principals that are granted access to use the KMS key for encryption and decryption, only used if `create_kms_key` is `true` | `list(string)` | <pre>[<br>  "logs.us-east-1.amazonaws.com"<br>]</pre> | no |
| <a name="input_vpcs"></a> [vpcs](#input\_vpcs) | Associate a private hosted zone to the specified VPC(s).<br>Ignored if `public` is set to `true`.<br>Required if `public` is set to `false`. | <pre>set(object({<br>    id     = string<br>    region = string<br>  }))</pre> | `[]` | no |
| <a name="input_zone_domain_name"></a> [zone\_domain\_name](#input\_zone\_domain\_name) | Domain name to use for creating the hosted zone | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_delegation_set_id"></a> [delegation\_set\_id](#output\_delegation\_set\_id) | ID of the Route53 Delegation Set |
| <a name="output_kms_key_alias_id"></a> [kms\_key\_alias\_id](#output\_kms\_key\_alias\_id) | Alias ID of KMS Key (if created) |
| <a name="output_kms_key_arn"></a> [kms\_key\_arn](#output\_kms\_key\_arn) | ARN of KMS Key (as created or supplied) |
| <a name="output_log_group_arn"></a> [log\_group\_arn](#output\_log\_group\_arn) | Log group ARN (as created or supplied) |
| <a name="output_log_group_name"></a> [log\_group\_name](#output\_log\_group\_name) | Log group name (if created) |
| <a name="output_name_servers"></a> [name\_servers](#output\_name\_servers) | A list of name servers associated with the hosted zone |
| <a name="output_query_log_config_arn"></a> [query\_log\_config\_arn](#output\_query\_log\_config\_arn) | ARN of Route53 Query log config |
| <a name="output_query_log_config_id"></a> [query\_log\_config\_id](#output\_query\_log\_config\_id) | ID of Route53 Query log config |
| <a name="output_resource_policy_id"></a> [resource\_policy\_id](#output\_resource\_policy\_id) | ID of Route53 Query Log policy (if created) |
| <a name="output_zone_arn"></a> [zone\_arn](#output\_zone\_arn) | ARN of the hosted zone |
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | ID of the hosted zone |
| <a name="output_zone_name"></a> [zone\_name](#output\_zone\_name) | Name of the hosted zone |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
