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