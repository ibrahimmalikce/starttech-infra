#!/bin/bash
set -e

exec > >(tee /var/log/userdata.log | logger -t userdata -s 2>/dev/console) 2>&1
echo "=== StartTech userdata start: $(date) ==="

# Update and install dependencies
dnf update -y
dnf install -y docker amazon-cloudwatch-agent aws-cli

systemctl enable docker
systemctl start docker

# Login to ECR
aws ecr get-login-password --region ${aws_region} \
  | docker login --username AWS --password-stdin \
    "$(echo ${ecr_image_uri} | cut -d/ -f1)"

# Fetch MongoDB URI from SSM
MONGODB_URI=$(aws ssm get-parameter \
  --name "${mongodb_ssm_path}" \
  --with-decryption \
  --region ${aws_region} \
  --query Parameter.Value \
  --output text)

# Pull and run the backend container
docker pull ${ecr_image_uri}

docker run -d \
  --name starttech-backend \
  --restart always \
  -p 8080:8080 \
  -e PORT=8080 \
  -e MONGODB_URI="$MONGODB_URI" \
  -e REDIS_ADDR="${redis_endpoint}:6379" \
  -e ENV=production \
  --log-driver awslogs \
  --log-opt awslogs-region=${aws_region} \
  --log-opt awslogs-group=${log_group_name} \
  --log-opt awslogs-stream="$(curl -s http://169.254.169.254/latest/meta-data/instance-id)" \
  ${ecr_image_uri}

# CloudWatch Agent config
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'EOF'
{
  "agent": {
    "metrics_collection_interval": 60
  },
  "metrics": {
    "metrics_collected": {
      "cpu": {
        "measurement": ["cpu_usage_idle", "cpu_usage_user"],
        "metrics_collection_interval": 60
      },
      "mem": {
        "measurement": ["mem_used_percent"],
        "metrics_collection_interval": 60
      }
    }
  }
}
EOF

systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent

echo "=== StartTech userdata complete: $(date) ==="