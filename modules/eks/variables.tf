terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs used by the managed node groups."
  type        = list(string)
}

variable "cluster_subnet_ids" {
  description = "Public subnet IDs used by the EKS cluster control-plane ENIs."
  type        = list(string)
}

variable "node_groups" {
  description = "Managed node groups to create."
  type = map(object({
    instance_types = list(string)
    capacity_type  = string
    scaling_config = object({
      desired_size = number
      min_size     = number
      max_size     = number
    })
  }))
}

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public EKS API endpoint."
  type        = list(string)
}

variable "console_principal_arn" {
  description = "IAM principal ARN granted view access to the EKS cluster."
  type        = string
  default     = "arn:aws:iam::790954697386:root"
}

variable "eks_addon_versions" {
  description = "Versions of the managed EKS add-ons."
  type = object({
    pod_identity_agent = string
    vpc_cni            = string
    coredns            = string
    external_dns       = string
    kube_proxy         = string
  })
  default = {
    pod_identity_agent = "v1.4.1-eksbuild.3"
    vpc_cni            = "v1.23.3-eksbuild.2"
    coredns            = "v1.14.7-eksbuild.42"
    external_dns       = "v0.24.0-eksbuild.2"
    kube_proxy         = "v1.37.0-eksbuild.45"
  }
}
