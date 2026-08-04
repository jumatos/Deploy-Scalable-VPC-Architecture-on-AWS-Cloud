variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "devops-project-02"
}

variable "environment" {
  description = "Deployment environment (local, dev, staging, prod)"
  type        = string
  default     = "local"
}


variable "bastion_vpc_cidr" {
  description = "CIDR block for the bastion VPC"
  type        = string
  default     = "192.168.0.0/16"
}

variable "app_vpc_cidr" {
  description = "CIDR block for the application VPC"
  type        = string
  default     = "10.10.0.0/16"
}

  variable "availability_zones" {
    description = "Availability zones for subnet distribution"
    type        = list(string)
    default     = ["us-east-1a", "us-east-1b"]
  }

  variable "bastion_public_subnets" {
    description = "Public subnets for the bastion VPC"
    type        = list(string)
    default     = ["192.168.1.0/24", "192.168.2.0/24"]
  }


variable "app_subnets" {
  description = "Subnet CIDRs for application VPC - [public-1a, public-1b, private-1a, private-1b]"
  type        = list(string)
  default    = ["10.10.1.0/24", "10.10.2.0/24", "10.10.11.0/24", "10.10.12.0/24"]
}

