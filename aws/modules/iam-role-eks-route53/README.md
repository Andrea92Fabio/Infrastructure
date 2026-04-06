# Module _iam-role-eks-route53_

# Overview

IAM role granting write access to the record sets in one or more Route53 zones, to be assumed by `serviceaccount` resources in an EKS cluster.

This is so tooling deployments such as [external-dns](https://github.com/kubernetes-sigs/external-dns) can work.
