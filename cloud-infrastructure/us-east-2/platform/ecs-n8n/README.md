# N8N ECS Infrastructure

This Terragrunt project deploys a complete n8n workflow automation platform on AWS ECS (Elastic Container Service) with a distributed architecture.

## Architecture Overview

The infrastructure consists of the following main components:

- ECS Fargate Cluster with Application Load Balancer
- Service Discovery using AWS CloudMap
- N8N Editor and Webhook services with external access
- Worker services (n8n-worker and Redis) running internally
- EFS (Elastic File System) for persistent storage

### Components Breakdown

#### 1. ECS Cluster (`cluster/`)
- Fargate-only cluster named "ecommerce-staging"
- External Application Load Balancer
- EFS integration for persistent storage
- Auto-scaling configuration (min: 0, max: 0)

#### 2. Service Discovery (`cloudmap/`)
- Private DNS namespace: `staging.ecommerce.internal`
- VPC integration with ecommerce-VPC

#### 3. Application Services (`apps/`)

##### N8N Editor
- Image: n8n:1.91.1
- Resources: 512 CPU units, 1024MB memory
- External access via ALB
- Domain: editor.myorg.ai
- EFS volume mapping for persistence
- Secrets Manager access for configuration

##### N8N Webhook
- Image: n8n:1.91.1
- Resources: 256 CPU units, 512MB memory
- External access via ALB
- Domain: webhook.myorg.ai
- EFS volume mapping for persistence

#### 4. Worker Services (`workers/`)

##### N8N Worker
- Image: n8n:1.91.1
- Resources: 256 CPU units, 512MB memory
- Internal service (no ALB)
- Runs in worker mode

##### Redis
- Image: redis:7.4.2
- Resources: 256 CPU units, 512MB memory
- Internal service (no ALB)
- Used for caching and queue management

## Network Architecture

- VPC: ecommerce-VPC
- Private subnets for ECS tasks
- Public subnets for ALB
- Service discovery via private DNS namespace

## Security

- IAM roles and policies for service execution
- Secrets Manager integration for sensitive data
- Security groups for network access control
- HTTPS termination at ALB level

## Scaling Configuration

All services are currently configured with autoscaling:
- Editor: min 0, max 0
- Webhook: min 0, max 0
- Worker: min 0, max 0
- Redis: min 0, max 0

## Scheduling

The infrastructure includes optional scheduling capabilities (currently disabled):
- Stop time: 2 AM UTC daily
- Start time: 10 AM UTC (Monday-Friday)

## Health Monitoring

- Health check path: `/healthz`
- ALB health checks enabled
- CloudWatch integration for monitoring

## Prerequisites

- AWS Account with appropriate permissions
- Terragrunt installed
- Access to AWS ECR repository: 123456789012.dkr.ecr.us-east-2.amazonaws.com

## Important Notes

1. EFS is used for persistent storage of n8n data
2. Services are deployed in the us-east-2 region
3. Domain myorg.ai must be configured in Route53
4. Secrets should be stored in AWS Secrets Manager under the path `/ecs/n8n-editor-*`

## Related Documentation

- [N8N Documentation](https://docs.n8n.io/)
- [AWS ECS Documentation](https://docs.aws.amazon.com/ecs/)
