output "alb_dns_name" { value = aws_lb.main.dns_name }
output "alb_arn_suffix" { value = aws_lb.main.arn_suffix }
output "target_group_arn_suffix" { value = aws_lb_target_group.backend.arn_suffix }
output "asg_name" { value = aws_autoscaling_group.backend.name }
output "ecr_repository_url" { value = aws_ecr_repository.backend.repository_url }