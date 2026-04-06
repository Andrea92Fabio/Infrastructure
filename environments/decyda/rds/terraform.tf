terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.0"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend-config in the pipeline
    # -backend-config="bucket=decyda-networking-dev-terraform-state"
    # -backend-config="key=rds.tfstate"
    # -backend-config="region=eu-south-1"
  }
}
