terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

variable "env" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "public_subnet_cidrs" {
  type = list(string)
}

variable "private_subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "enable_nat_gateway" {
  type = bool
}
