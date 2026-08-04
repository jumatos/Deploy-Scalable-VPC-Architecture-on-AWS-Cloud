#Bastion VPC

resource "aws_vpc" "bastion_vpc" {
  cidr_block           = var.bastion_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-vpc"
    }
  )
}