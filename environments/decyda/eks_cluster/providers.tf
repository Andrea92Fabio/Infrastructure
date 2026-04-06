provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

# Read networking outputs dynamically
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = join("-", compact([var.namespace, var.state_component, var.environment, "terraform-state"]))
    key    = "network.tfstate"
    region = data.aws_region.current.id
  }
}
