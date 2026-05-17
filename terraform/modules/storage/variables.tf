variable "environment" { type = string }
variable "frontend_bucket_name" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "redis_security_group_id" { type = string }
variable "redis_node_type" { type = string }
variable "alb_dns_name" { type = string }