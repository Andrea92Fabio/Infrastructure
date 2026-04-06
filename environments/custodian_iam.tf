module "custodian_iam_role" {
  source = "../../aws/modules/custodian-iam-assume-role"

  namespace   = "decyda"
  environment = "dev"

  principal_role_arn = "arn:aws:iam::089648475292:user/terraform-azure-user"
  pass_roles         = []
}