variable "enable_nat_gateway" {
  description = "Whether to create a NAT gateway for private subnet egress."
  type        = bool
  default     = true
}

variable "enable_jump_host" {
  description = "Whether to create the jump host and its security group."
  type        = bool
  default     = true
}

variable "enable_eks" {
  description = "Whether to create the EKS cluster and managed node groups."
  type        = bool
  default     = true
}

variable "jump_host_ami" {
  description = "AMI ID to use for the jump host."
  type        = string
  default     = "ami-0cd977c8141478382"
}

variable "jump_host_instance_type" {
  description = "EC2 instance type to use for the jump host."
  type        = string
  default     = "t2.micro"
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "dope-eks"
}

variable "eks_cluster_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.37"
}

variable "eks_public_access_cidrs" {
  description = "CIDRs allowed to reach the public EKS API endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "console_principal_arn" {
  description = "IAM principal ARN granted cluster-wide administrative access to EKS."
  type        = string
  default     = "arn:aws:iam::790954697386:root"
}

variable "eks_node_groups" {
  description = "Managed EKS node groups."
  type = map(object({
    instance_types = list(string)
    capacity_type  = string
    scaling_config = object({
      desired_size = number
      min_size     = number
      max_size     = number
    })
  }))
  default = {
    default = {
      instance_types = ["c7i-flex.large"]
      capacity_type  = "ON_DEMAND"
      scaling_config = {
        desired_size = 2
        min_size     = 1
        max_size     = 3
      }
    }
  }
}
