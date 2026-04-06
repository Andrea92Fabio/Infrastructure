# Terraform AWS Provider configuration
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      "TerraformVersion"       = var.terraform_version
      "TerraformModuleVersion" = var.terraform_module_version
    }
  }
}

