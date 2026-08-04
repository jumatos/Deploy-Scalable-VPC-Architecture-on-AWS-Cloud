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


#Bastion - Internet Gateway
resource "aws_internet_gateway" "bastion" {
  vpc_id = aws_vpc.bastion_vpc.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-igw"
    }
  )
}

#Bastion - Public Subnets (2 AZs)

resource "aws_subnet" "bastion_public" {
  count = length(var.availability_zones)

  vpc_id            = aws_vpc.bastion_vpc.id
  cidr_block        = var.bastion_public_subnets[count.index]
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-public-${var.availability_zones[count.index]}"
    }
  )
}

# Bastion - Public Route table

resource "aws_route_table" "bastion_public" {
  vpc_id = aws_vpc.bastion_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.bastion.id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-public-rt"
    }
  )
}

resource "aws_route_table_association" "bastion_public" {
  count = length(var.availability_zones)

  subnet_id      = aws_subnet.bastion_public[count.index].id
  route_table_id = aws_route_table.bastion_public.id
}

