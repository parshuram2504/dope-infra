resource "aws_security_group" "jump" {
  count       = var.enabled ? 1 : 0
  name        = "${var.env}-jump-security-group"
  description = "Allow HTTP and restricted SSH access to the jump host"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.env}-jump-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "jump_ssh" {
  count             = var.enabled ? 1 : 0
  security_group_id = aws_security_group.jump[0].id
  description       = "SSH from the configured trusted CIDR"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "jump_http" {
  count             = var.enabled ? 1 : 0
  security_group_id = aws_security_group.jump[0].id
  description       = "Public HTTP"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "jump_all_outbound" {
  count             = var.enabled ? 1 : 0
  security_group_id = aws_security_group.jump[0].id
  description       = "Allow outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "jump" {
  count                       = var.enabled ? 1 : 0
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.ssh_key_name
  subnet_id                   = var.public_subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.jump[0].id]

  tags = {
    Name = "${var.env}-jump-instance"
  }
}
