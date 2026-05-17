# starttech-infra

Terraform infrastructure for StartTech — manages all AWS resources.

## Architecture
Internet → CloudFront → S3 (React frontend)
↘
ALB (public subnets)
↓
ASG — EC2 instances (private subnets)
↓              ↓
ElastiCache     MongoDB Atlas
(Redis)

## Modules

| Module | Resources |
|--------|-----------|
| `networking` | VPC, subnets, IGW, NAT Gateways, Security Groups |
| `compute` | ECR, Launch Template, ALB, Target Group, ASG, IAM |
| `storage` | S3, CloudFront, ElastiCache Redis |
| `monitoring` | CloudWatch Log Groups, Dashboard, Alarms |

## Infrastructure Values

| Resource | Value |
|----------|-------|
| Region | eu-west-1 |
| VPC CIDR | 10.0.0.0/16 |
| ALB DNS | starttech-prod-alb-1625860634.eu-west-1.elb.amazonaws.com |
| CloudFront Domain | dt0asqnm05hbg.cloudfront.net |
| S3 Bucket | starttech-frontend-malik-2026 |
| ASG Name | starttech-prod-backend-asg |
| ECR Repo | 160885273554.dkr.ecr.eu-west-1.amazonaws.com/starttech-backend |

## First Time Setup

### 1. Store MongoDB URI in SSM
aws ssm put-parameter --name "/starttech/prod/mongodb_uri" --value "YOUR_MONGODB_URI" --type SecureString --region eu-west-1

### 2. Deploy infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
```

## CI/CD Pipeline

Push to `main` with changes under `terraform/` triggers:
1. Terraform plan on all PRs
2. Terraform apply on merge to main

## GitHub Secrets Required

| Secret | Value |
|--------|-------|
| `AWS_ACCESS_KEY_ID` | IAM user access key |
| `AWS_SECRET_ACCESS_KEY` | IAM user secret key |

## Monitoring

- **Dashboard** — AWS Console → CloudWatch → Dashboards → StartTech-prod
- **Log groups** — `/starttech/prod/backend` and `/starttech/prod/frontend`
- **Alarms** — CPU high, unhealthy hosts, 5xx errors