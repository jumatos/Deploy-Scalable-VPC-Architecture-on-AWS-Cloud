output "bastion_security_group_id" {
  description = "Security Group ID assigned to the bastion"
  value       = aws_security_group.bastion.id
}

output "alb_security_group_id" {
  description = "Security Group ID assigned to the ALB"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Security Group ID assigned to private application instances"
  value       = aws_security_group.app.id
}