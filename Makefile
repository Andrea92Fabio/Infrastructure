# Makefile for Terraform project (Networking + EKS)

SHELL := /bin/bash
TF    ?= terraform
TFLINT ?= tflint

# ====== Config ======
ENV        ?= dev
COMPONENT  ?= eks   # eks|networking

# Component-specific settings (mirrors pipeline!)
ifeq ($(COMPONENT),networking)
  WORKDIR        := environments/decyda/networking
  TFVARS         := $(WORKDIR)/decyda_$(ENV).tfvars
  BACKEND_BUCKET := decyda-networking-$(ENV)-terraform-state
  BACKEND_KEY    := network.tfstate
  BACKEND_REGION := eu-south-1
endif

ifeq ($(COMPONENT),eks)
  WORKDIR        := environments/decyda/eks_cluster
  TFVARS         := decyda-k8s-$(ENV).tfvars
  BACKEND_BUCKET := decyda-networking-$(ENV)-terraform-state
  BACKEND_KEY    := eks_cluster.tfstate
  BACKEND_REGION := eu-south-1
endif

# ====== Targets ======
.PHONY: help init plan apply destroy validate fmt lint clean

help:
	@echo "Usage: make <target> [COMPONENT=eks|networking] [ENV=dev]"
	@echo ""
	@echo "Targets:"
	@echo "  init      - terraform init with backend config"
	@echo "  plan      - terraform plan"
	@echo "  apply     - terraform apply"
	@echo "  destroy   - terraform destroy"
	@echo "  validate  - terraform validate"
	@echo "  fmt       - terraform fmt -recursive"
	@echo "  lint      - run tflint"
	@echo "  clean     - remove .terraform cache and lockfile"

init:
	$(TF) -chdir=$(WORKDIR) init \
		-backend=true \
		-backend-config="bucket=$(BACKEND_BUCKET)" \
		-backend-config="key=$(BACKEND_KEY)" \
		-backend-config="region=$(BACKEND_REGION)"

plan:
	$(TF) -chdir=$(WORKDIR) plan -var-file=$(TFVARS)

apply:
	$(TF) -chdir=$(WORKDIR) apply -var-file=$(TFVARS)

destroy:
	$(TF) -chdir=$(WORKDIR) destroy -var-file=$(TFVARS)

validate:
	$(TF) -chdir=$(WORKDIR) validate

fmt:
	$(TF) fmt -recursive

lint:
	$(TFLINT) --chdir=$(WORKDIR)

clean:
	rm -rf $(WORKDIR)/.terraform $(WORKDIR)/.terraform.lock.hcl
providers:
	$(TF) providers -chdir=$(WORKDIR)
