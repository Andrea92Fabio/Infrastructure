output "key_arn" { value = aws_kms_key.this.arn }
output "key_id" { value = aws_kms_key.this.key_id }
output "alias" { value = try(aws_kms_alias.this[0].name, null) }
