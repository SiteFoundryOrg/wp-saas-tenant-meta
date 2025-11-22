# Get EKS cluster data to access OIDC issuer URL
data "aws_eks_cluster" "main" {
  name     = var.cluster_name
}

output "oidc_issuer" {
  description = "OIDC issuer URL"
  value       = replace(data.aws_eks_cluster.main.identity[0].oidc[0].issuer, "https://", "")
}

output "cluster_filter_tag" {
  description = "Filter tag for the EKS cluster"
  value       = {
    name   = "tag:kubernetes.io/cluster/${var.cluster_name}"
    values = ["owned"]
  }
}