terraform {
  required_version = ">= 1.3.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.11.0, < 3.0.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.22.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.11.0"
    }
  }
}


# AWS provider scoped to module (region comes from var.region)
provider "aws" {
  region = var.region
}

# EKS connection details
data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

data "aws_eks_cluster_auth" "this" {
  name = var.cluster_name
}

# Kubernetes & Helm providers wired to the EKS cluster
provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = length(data.aws_eks_cluster.this.certificate_authority) > 0 ? base64decode(data.aws_eks_cluster.this.certificate_authority[0].data) : ""
  token                  = data.aws_eks_cluster_auth.this.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.this.endpoint
    cluster_ca_certificate = length(data.aws_eks_cluster.this.certificate_authority) > 0 ? base64decode(data.aws_eks_cluster.this.certificate_authority[0].data) : ""
    token                  = data.aws_eks_cluster_auth.this.token
  }
}


# Lookup most recent ISSUED ACM certificate for your wildcard/domain
data "aws_acm_certificate" "cert" {
  domain      = var.acm_domain_name # e.g., "*.dev.decyda.com"
  statuses    = ["ISSUED"]
  most_recent = true
}

# Ensure namespace exists
resource "kubernetes_namespace" "ns" {
  metadata {
    name = var.namespace
  }
}

# Install/upgrade ingress-nginx with NLB annotations (TLS at NLB; backend HTTP)
resource "helm_release" "ingress_nginx" {
  name             = var.release_name
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  namespace        = kubernetes_namespace.ns.metadata[0].name
  create_namespace = false

  # Service type
  set {
    name  = "controller.service.type"
    value = "LoadBalancer"
  }

  # --- Annotations required for NLB + ACM TLS termination ---
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-type"
    value = "nlb"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-scheme"
    value = "internet-facing"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-ssl-cert"
    value = data.aws_acm_certificate.cert.arn
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-ssl-ports"
    value = "443"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-backend-protocol"
    value = "http"
  }
  set {
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/aws-load-balancer-nlb-target-type"
    value = "ip"
  }

  # Map 443 at the LB to HTTP backend in NGINX (TLS terminates at NLB)
  set {
    name  = "controller.service.ports.http"
    value = "80"
  }
  set {
    name  = "controller.service.ports.https"
    value = "443"
  }
  set {
    name  = "controller.service.targetPorts.http"
    value = "http"
  }
  set {
    name  = "controller.service.targetPorts.https"
    value = "http"
  }

  timeout = 600
  wait    = true
}

# Give the controller a moment to allocate the NLB hostname
resource "time_sleep" "wait_for_nlb" {
  depends_on      = [helm_release.ingress_nginx]
  create_duration = "30s"
}

# Read back the created Service to expose the NLB hostname as an output (defined in outputs.tf)
data "kubernetes_service" "svc" {
  depends_on = [time_sleep.wait_for_nlb]
  metadata {
    name      = "${var.release_name}-controller"
    namespace = var.namespace
  }
}
