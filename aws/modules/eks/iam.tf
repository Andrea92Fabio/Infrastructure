#############################################
# Node IAM role + managed policy attachments
#############################################

data "aws_iam_policy_document" "eks_node_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eks_node" {
  name               = "${var.cluster_name}-node-role"
  assume_role_policy = data.aws_iam_policy_document.eks_node_trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "node_AmazonEKSWorkerNodePolicy" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "node_AmazonEKS_CNI_Policy" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "node_AmazonEC2ContainerRegistryReadOnly" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

#############################################
# EBS CSI controller: Pod Identity IAM role
#############################################

resource "aws_iam_role" "ebs_pod_identity" {
  name = "${var.cluster_name}-ebs-csi-pod-id"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "pods.eks.amazonaws.com" },
      Action    = ["sts:AssumeRole", "sts:TagSession"],
      Condition = {
        StringEquals = {
          "aws:SourceAccount" = data.aws_caller_identity.current.account_id
        },
        ArnLike = {
          "aws:SourceArn" = "arn:aws:eks:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:cluster/${var.cluster_name}"
        }
      }
    }]
  })

  tags = merge(var.tags, {
    "Name" = "${var.cluster_name}-ebs-csi-pod-id"
  })
}

resource "aws_iam_role_policy_attachment" "ebs_pod_identity_policy" {
  role       = aws_iam_role.ebs_pod_identity.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}


#############################################
# EKS Access API entries / associations
#############################################

# Admin principal → gets cluster-admin via Access API
resource "aws_eks_access_entry" "eks_admin" {
  count         = var.eks_admin_principal_arn != "" ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_admin_principal_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "eks_admin_cluster" {
  count         = var.eks_admin_principal_arn != "" ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_admin_principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope { type = "cluster" }
}

# Node role entry so we can avoid aws-auth map roles
resource "aws_eks_access_entry" "node_role" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_iam_role.eks_node.arn
  type          = "EC2_LINUX"
}

# Optional: pipeline principal + cluster-admin association
resource "aws_eks_access_entry" "pipeline" {
  count         = var.eks_pipeline_principal_arn != "" ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_pipeline_principal_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "pipeline_admin" {
  count         = var.eks_pipeline_principal_arn != "" ? 1 : 0
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.eks_pipeline_principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope { type = "cluster" }
}
