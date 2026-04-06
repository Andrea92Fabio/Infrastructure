region  = "eu-south-1"
project = "decyda"
env     = "dev"
# Multi-repo example
repository_names = [
  "teletubbies-frontend",
  "teletubbies-backend",
  "teletubbies-db"
]
image_tag_mutability       = "MUTABLE"
scan_on_push               = true
lifecycle_policy_keep_last = 10
force_delete               = false
extra_tags = {
  ManagedBy = "Terraform"
  Owner     = "Platform"
}
