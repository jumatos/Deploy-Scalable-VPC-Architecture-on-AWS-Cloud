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

  route {
    cidr_block         = var.app_vpc_cidr
    transit_gateway_id = aws_ec2_transit_gateway.main.id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-public-rt"
    }
  )

  depends_on = [
    aws_ec2_transit_gateway_vpc_attachment.bastion,
    aws_ec2_transit_gateway_vpc_attachment.app
  ]
}

resource "aws_route_table_association" "bastion_public" {
  count = length(var.availability_zones)

  subnet_id      = aws_subnet.bastion_public[count.index].id
  route_table_id = aws_route_table.bastion_public.id
}

# Application VPC

resource "aws_vpc" "app" {
  cidr_block           = var.app_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-vpc"
    }
  )
}


# Application - Internet Gateway

resource "aws_internet_gateway" "app" {
  vpc_id = aws_vpc.app.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-igw"
    }
  )
}


# Application - Public Subnets (for ALB, NAT Gateway)

resource "aws_subnet" "app_public" {
  for_each = { for idx, az in var.availability_zones : az => idx }

  vpc_id            = aws_vpc.app.id
  cidr_block        = var.app_subnets[each.value]
  availability_zone = each.key

  map_public_ip_on_launch = true

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-public-${each.key}"
    }
  )
}


# Application - Private Subnets (for ASG, app servers)

resource "aws_subnet" "app_private" {
  for_each = { for idx, az in var.availability_zones : az => idx + 2 }

  vpc_id            = aws_vpc.app.id
  cidr_block        = var.app_subnets[each.value]
  availability_zone = each.key


  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-private-${each.key}"
    }
  )
}


# Application - Public Route table

resource "aws_route_table" "app_public" {
  vpc_id = aws_vpc.app.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app.id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-public-rt"
    }
  )
}

resource "aws_route_table_association" "app_public" {
  for_each = aws_subnet.app_public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.app_public.id
}


# Application - Elastic IP (for NAT Gateway)

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-nat-eip"
    }
  )
}

# Application = Nat Gateway

resource "aws_nat_gateway" "app" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.app_public[var.availability_zones[0]].id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-nat-gateway"
    }
  )

  depends_on = [aws_internet_gateway.app]
}

# Application - Private Route Table

resource "aws_route_table" "app_private" {
  vpc_id = aws_vpc.app.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.app.id
  }

  route {
    cidr_block         = var.bastion_vpc_cidr
    transit_gateway_id = aws_ec2_transit_gateway.main.id
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-private-rt"
    }
  )

  depends_on = [
    aws_ec2_transit_gateway_vpc_attachment.bastion,
    aws_ec2_transit_gateway_vpc_attachment.app
  ]
}


resource "aws_route_table_association" "app_private" {
  for_each = aws_subnet.app_private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.app_private.id

}
