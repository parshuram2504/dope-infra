module "network" {
  source = "./modules/network"

  env                  = local.env
  vpc_cidr             = local.vpc_cidr
  azs                  = local.azs
  public_subnet_cidrs  = local.public_subnet_cidrs
  private_subnets      = local.private_subnets
  enable_nat_gateway   = var.enable_nat_gateway
}

module "jump_host" {
  source = "./modules/jump_host"

  enabled         = var.enable_jump_host
  env             = local.env
  ami             = var.jump_host_ami
  instance_type   = var.jump_host_instance_type
  ssh_key_name    = local.jump_host_ssh_key_name
  vpc_id          = module.network.vpc_id
  public_subnet_id = module.network.public_subnet_ids[0]
}

moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.main
}

moved {
  from = aws_internet_gateway.main
  to   = module.network.aws_internet_gateway.main
}

moved {
  from = aws_subnet.public
  to   = module.network.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}

moved {
  from = aws_route_table.public_route_table
  to   = module.network.aws_route_table.public_route_table
}

moved {
  from = aws_route_table_association.public_route_table_association
  to   = module.network.aws_route_table_association.public_route_table_association
}

moved {
  from = aws_route_table.private
  to   = module.network.aws_route_table.private
}

moved {
  from = aws_route_table_association.private_route_association
  to   = module.network.aws_route_table_association.private_route_association
}

moved {
  from = aws_eip.nat_eip
  to   = module.network.aws_eip.nat_eip
}

moved {
  from = aws_nat_gateway.nat_gateway
  to   = module.network.aws_nat_gateway.nat_gateway
}

moved {
  from = aws_security_group.jump
  to   = module.jump_host.aws_security_group.jump
}

moved {
  from = aws_vpc_security_group_ingress_rule.jump_ssh
  to   = module.jump_host.aws_vpc_security_group_ingress_rule.jump_ssh
}

moved {
  from = aws_vpc_security_group_ingress_rule.jump_http
  to   = module.jump_host.aws_vpc_security_group_ingress_rule.jump_http
}

moved {
  from = aws_vpc_security_group_egress_rule.jump_all_outbound
  to   = module.jump_host.aws_vpc_security_group_egress_rule.jump_all_outbound
}

moved {
  from = aws_instance.jump
  to   = module.jump_host.aws_instance.jump
}
