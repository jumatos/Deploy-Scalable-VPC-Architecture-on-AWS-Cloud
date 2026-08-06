# Bastion Security Group
resource "aws_security_group" "bastion" {
  name        = "${local.name_prefix}-bastion-sg"
  description = "Control access to the basiton host"
  vpc_id      = aws_vpc.bastion_vpc.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-bastion-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "bastion_ssh_from_admin" {
  security_group_id = aws_security_group.bastion.id

  description = "Allow SSH access from administration CIDR"
  cidr_ipv4   = var.admin_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"


}

resource "aws_vpc_security_group_egress_rule" "bastion_all_outbound" {
  security_group_id = aws_security_group.bastion.id
  description       = "Allow the bastion host to initiate outbound connections"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Application Load balancer security group

resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb-sg"
  description = "Control access to the application load balancer"
  vpc_id      = aws_vpc.app.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-alb-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "alb_http_from_internet" {
  security_group_id = aws_security_group.alb.id

  description = "Allow public HTTP traffic"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = var.application_port
  to_port     = var.application_port
  ip_protocol = "tcp"
}

# Private aplication Security Group

resource "aws_security_group" "app" {
  name        = "${local.name_prefix}-app-sg"
  description = "Control access to private application instances"
  vpc_id      = aws_vpc.app.id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.name_prefix}-app-sg"
    }
  )
}

resource "aws_vpc_security_group_ingress_rule" "app_http_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id

  description = "Allow HTTP only from the ALB"
  from_port   = var.application_port
  to_port     = var.application_port
  ip_protocol = "tcp"
}


resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_bastion" {
  security_group_id = aws_security_group.app.id

  description = "Allow SSH from the bastion subnet through Transit Gateway"
  cidr_ipv4   = var.bastion_public_subnets[0]
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}
# ALB-to-Application egress

resource "aws_vpc_security_group_egress_rule" "alb_http_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id

  description = "Allow the ALB to send HTTP traffic to application instances"
  from_port   = var.application_port
  to_port     = var.application_port
  ip_protocol = "tcp"
}

# Application outbound access

resource "aws_vpc_security_group_egress_rule" "app_all_outbound" {
  security_group_id = aws_security_group.app.id

  description = "Allow application instances to initiate outbound connections"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}


