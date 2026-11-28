variable "enable_nat_gateway" {
  description = "Whether to create a NAT gateway for private subnet egress."
  type        = bool
  default     = true
}

variable "enable_eks" {
  description = "Whether to create the EKS cluster and node group."
  type        = bool
  default     = true
}

variable "enable_jump_host" {
  description = "Whether to create the jump host and its security group."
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
