region = "eu-south-1"

namespace   = "decyda"
tenant      = "networking"
environment = "dev"

vpc_cidr = "10.240.0.0/16"

terraform_version        = "1.7.5"
terraform_module_version = "1.0.0"

dns_domain            = "dev.decyda.com"
create_delegation_set = true

app_security_group_ids = []
