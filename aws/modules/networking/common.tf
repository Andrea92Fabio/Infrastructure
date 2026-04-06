locals {

  db_subnet_group_name_suffix                 = "-rds-subnet-group"
  computed_database_private_subnet_group_name = "${var.network_vpc_name}${local.db_subnet_group_name_suffix}"
}

locals {

  computed_tags = merge(
    var.tags,
    {
      "ProvisionedBy"          = "Terraform"
      "TerraformVersion"       = var.terraform_version
      "TerraformModuleVersion" = file("${path.module}/../../version.txt")
    }
  )
}
