output "vpc_id" {
  value = module.networking.vpc_id
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "frontend_bucket_name" {
  value = module.storage.frontend_bucket_name
}

output "cloudfront_distribution_id" {
  value = module.storage.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  value = module.storage.cloudfront_domain_name
}

output "redis_endpoint" {
  value     = module.storage.redis_endpoint
  sensitive = true
}

output "asg_name" {
  value = module.compute.asg_name
}

output "ecr_repository_url" {
  value = module.compute.ecr_repository_url
}

output "backend_log_group" {
  value = module.monitoring.backend_log_group_name
}