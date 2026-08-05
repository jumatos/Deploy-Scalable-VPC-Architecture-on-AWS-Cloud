# Transit Gateway

resource "aws_ec2_transit_gateway" "main" {
  description = "Transit Gateway connection Bastion and Application VPCs"

  dns_support                     = "enable"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-tgw"
    }
  )

}


# Transit Gateway - Bastion VPC attachment

resource "aws_ec2_transit_gateway_vpc_attachment" "bastion" {
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.bastion_vpc.id

  subnet_ids = [
    for subnet in aws_subnet.bastion_public : subnet.id

  ]

  dns_support = "enable"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-tgw-attachment"
    }
  )

}


# Transit Gateway - Application VPC attachment



resource "aws_ec2_transit_gateway_vpc_attachment" "app" {
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = aws_vpc.app.id

  subnet_ids = [
    for az in var.availability_zones :
    aws_subnet.app_private[az].id
  ]

  dns_support = "enable"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-tgw-attachment"
    }
  )
}