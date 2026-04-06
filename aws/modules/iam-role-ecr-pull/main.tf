# ============================================
# Purpose: Allow EKS workloads to pull images from ECR
# ============================================

module "assume_policy" {
  source = "../iam-assume-policy-document-eks-service-account"

  enabled                   = true
  iam_oidc_provider_arn     = var.iam_oidc_provider_arn
  kubernetes_oidc_provider  = var.kubernetes_oidc_provider
  kubernetes_namespace      = var.k8s_namespace
  kubernetes_serviceaccount = var.k8s_service_account_name
}

# ------------------------------
# IAM Role for ECR Read Access
# ------------------------------
resource "aws_iam_role" "ecr_pull_images" {
  name               = "ecr-pull-images"
  assume_role_policy = module.assume_policy.policy_json
}

# Attach read-only policy for ECR
resource "aws_iam_role_policy_attachment" "ecr_readonly_attach" {
  role       = aws_iam_role.ecr_pull_images.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# ------------------------------
# Kubernetes Service Account Creation
# ------------------------------
data "aws_eks_cluster" "cluster" {
  name = var.eks_cluster_name
}

data "aws_eks_cluster_auth" "cluster" {
  name = var.eks_cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}

resource "kubernetes_service_account" "ecr_reader" {
  metadata {
    name      = var.k8s_service_account_name
    namespace = var.k8s_namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.ecr_pull_images.arn
    }
  }
}
