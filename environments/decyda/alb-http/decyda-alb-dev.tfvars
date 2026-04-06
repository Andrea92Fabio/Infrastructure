region  = "eu-south-1"
project = "decyda"
env     = "dev"

cluster_name = "decyda-dev-eks"


network_state_bucket = "decyda-networking-dev-terraform-state"
network_state_key    = "network.tfstate"
network_state_region = "eu-south-1"

vpc_id                = ""
public_subnet_ids     = []
allowed_ingress_cidrs = ["0.0.0.0/0"]

tags = { Owner = "platform" }

route53_zone_id    = "Z0941448P0QH87W3FJ9T"
certificate_domain = "*.dev.decyda.com"
