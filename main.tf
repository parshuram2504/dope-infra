module "network" {
  source = "./modules/network"

  env                 = local.env
  vpc_cidr            = local.vpc_cidr
  azs                 = local.azs
  public_subnet_cidrs = local.public_subnet_cidrs
  private_subnets     = local.private_subnets
  enable_nat_gateway  = var.enable_nat_gateway
}

module "jump_host" {
  source = "./modules/jump_host"

  enabled          = var.enable_jump_host
  env              = local.env
  ami              = var.jump_host_ami
  instance_type    = var.jump_host_instance_type
  ssh_key_name     = local.jump_host_ssh_key_name
  vpc_id           = module.network.vpc_id
  public_subnet_id = module.network.public_subnet_ids[0]
}

module "eks" {
  source = "./modules/eks"
  count  = var.enable_eks ? 1 : 0

  cluster_name          = var.eks_cluster_name
  cluster_version       = var.eks_cluster_version
  cluster_subnet_ids    = module.network.public_subnet_ids
  subnet_ids            = module.network.private_subnet_ids
  node_groups           = var.eks_node_groups
  public_access_cidrs   = var.eks_public_access_cidrs
  console_principal_arn = var.console_principal_arn
  eks_addon_versions    = var.eks_addon_versions
}
