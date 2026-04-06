region          = "eu-south-1"
namespace       = "decyda"
tenant          = "k8s"
environment     = "dev"
state_component = "networking"

cluster_name    = "decyda-dev-eks"
cluster_version = "1.34"

# Primary (on-demand) node group — disabled to achieve Spot-only
instance_types = ["t3.medium"]
desired_size   = 0
min_size       = 0
max_size       = 1

# ---- Spot NG toggles/sizing ----
enable_spot_ng      = true
spot_min_size       = 1
spot_desired_size   = 3
spot_max_size       = 5
spot_instance_types = ["t3.medium", "t3a.medium", "t2.medium"]


# First bring-up: keep EBS KMS off; enable later (true) once stable
enable_envelope_kms   = true
enable_custom_ebs_kms = false

# DO NOT create any access entries via Terraform right now
#eks_admin_principal_arn    = ""
#eks_pipeline_principal_arn = ""

eks_admin_principal_arn    = "arn:aws:iam::089648475292:role/aws-reserved/sso.amazonaws.com/eu-west-2/AWSReservedSSO_EKSDevAdministrators_effb2d9d985b1fca"
eks_pipeline_principal_arn = "arn:aws:iam::089648475292:user/terraform-azure-user"
