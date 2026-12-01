variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.31"
}

variable "subnet_ids" {
  description = "Subnet IDs used by the EKS cluster and managed node groups."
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
  default = {}
}