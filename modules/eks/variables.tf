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
  description = "Private subnet IDs used by the EKS cluster and managed node groups."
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
