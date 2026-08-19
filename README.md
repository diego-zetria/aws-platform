[![Terragrunt CI](https://github.com/diego-zetria/aws-platform/actions/workflows/workflow.yml/badge.svg)](https://github.com/diego-zetria/aws-platform/actions/workflows/workflow.yml)
![Terraform](https://img.shields.io/badge/Terraform-1.10+-623CE4?logo=terraform)
![Terragrunt](https://img.shields.io/badge/Terragrunt-0.77+-4B275F)
![AWS](https://img.shields.io/badge/AWS-Multi--Region-FF9900?logo=amazonwebservices)
![License](https://img.shields.io/badge/license-MIT-blue)

# AWS Platform

Production-grade AWS infrastructure managed with **Terraform** and **Terragrunt**, following a multi-region, multi-environment architecture pattern. This repository contains the complete IaC for running containerized applications on ECS Fargate with supporting data, networking, identity, and observability layers.

## Architecture Overview

```mermaid
graph TB
    subgraph "us-east-1 (Primary)"
        subgraph Network1[Network]
            VPC1[VPC Multi-AZ] --> ALB1[ALB]
            VPC1 --> R53[Route 53]
            VPC1 --> CF[CloudFront CDN]
        end
        subgraph Compute1[Compute]
            ALB1 --> ECS1[ECS Fargate Cluster]
            LAMBDA1[Lambda Functions]
        end
        subgraph Data1[Data]
            RDS1[RDS Aurora PostgreSQL]
            REDIS1[ElastiCache Redis]
            S3_1[S3 Buckets]
            ECR1[ECR Registries]
        end
        subgraph Security1[Security]
            IAM1[IAM + OIDC]
            SM1[Secrets Manager]
            BACKUP1[AWS Backup]
        end
    end

    subgraph "us-east-2 (Secondary)"
        VPC2[VPC Multi-AZ] --> ECS2[ECS Fargate]
        ECR2[ECR]
    end

    subgraph CI/CD
        GHA[GitHub Actions] -->|OIDC Federation| IAM1
        GHA -->|Terragrunt Plan/Apply| ECS1
    end

    ECS1 --> RDS1
    ECS1 --> REDIS1
    ECS1 --> S3_1
```

```
aws-platform/
├── cloud-infrastructure/
│   ├── us-east-1/                    # Primary region
│   │   ├── baseline/                 # Budgets, security baseline
│   │   ├── data/                     # RDS Aurora, ECR, S3, Redis, Secrets Manager
│   │   ├── identity/                 # IAM roles, users, OIDC providers
│   │   ├── network/                  # VPC, Route53, ACM certificates, CloudMap
│   │   └── platform/                 # ECS apps, workers, Lambda, CloudFront, EC2
│   └── us-east-2/                    # Secondary region
│       ├── baseline/                 # Budgets
│       ├── data/                     # ECR, Secrets
│       ├── network/                  # VPC, ACM
│       └── platform/                 # ECS cluster, apps, secrets
├── _stacks/                          # Reusable Terraform modules
│   ├── ecs_apps/                     # ECS service + task definition + ALB rules
│   ├── ecs_cluster/                  # ECS cluster + ALB + capacity providers
│   ├── lambdas/                      # Lambda function module
│   ├── rds/                          # RDS Aurora monitoring
│   ├── iam-roles/                    # IAM role patterns (OIDC, cross-account)
│   └── ...
├── _cf-templates/                    # CloudFormation bootstrap templates
│   ├── identity-baseline.cf.yml      # IAM baseline
│   ├── terraform-backend.cf.yml      # S3 + DynamoDB state backend
│   └── _scp-policies/               # Service Control Policies
└── .github/workflows/                # GitHub Actions CI/CD
```

## Infrastructure Components

### Compute
| Resource | Description |
|----------|-------------|
| **ECS Fargate** | Multiple clusters across 2 regions, running containerized apps with Fargate Spot |
| **Lambda** | Event-driven functions for integrations, email pipelines, tracking |
| **EC2** | VPN endpoints and bastion hosts |

### Data
| Resource | Description |
|----------|-------------|
| **RDS Aurora** | PostgreSQL-compatible clusters (prod, staging, dev) with automated snapshots |
| **ElastiCache Redis** | In-memory caching layer |
| **S3** | Static assets, CDN origins, application storage |
| **ECR** | Container image registries per application |
| **Secrets Manager** | Centralized secret storage for all environments |

### Networking
| Resource | Description |
|----------|-------------|
| **VPC** | Multi-AZ VPCs with public/private/secure subnet tiers |
| **Route53** | DNS management with hosted zones |
| **ACM** | TLS certificates for all domains |
| **ALB / NLB** | Application and Network Load Balancers |
| **CloudFront** | CDN distributions for static content |
| **CloudMap** | Service discovery for ECS internal communication |

### Identity & Security
| Resource | Description |
|----------|-------------|
| **IAM Roles** | Least-privilege roles for ECS tasks, Lambda, CI/CD |
| **OIDC Providers** | GitHub Actions federation (no long-term credentials) |
| **SCP Policies** | Organization-level guardrails |
| **AWS Backup** | Automated backup policies |

### Observability
| Resource | Description |
|----------|-------------|
| **CloudWatch** | Log groups, metrics, alarms |
| **SNS** | Alert notifications |
| **Budget Alerts** | Cost monitoring with email notifications |

## Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Terraform | 1.10+ | Infrastructure provisioning |
| Terragrunt | 0.77+ | DRY configuration, dependency management |
| GitHub Actions | - | CI/CD with OIDC authentication |
| CloudFormation | - | Bootstrap templates (backend, IAM baseline) |

## Key Design Decisions

- **Terragrunt for DRY** -- Common variables (`common_vars.hcl`) and root configuration (`root.hcl`) eliminate repetition across environments and regions
- **Module-based architecture** -- Reusable `_stacks/` modules for ECS apps, clusters, Lambda, and IAM patterns
- **Multi-region** -- Primary (us-east-1) and secondary (us-east-2) regions with independent VPCs
- **Environment isolation** -- Separate Terragrunt configurations per environment (dev, staging, prod)
- **OIDC for CI/CD** -- GitHub Actions assumes IAM roles via OIDC federation, no stored credentials
- **Encrypted state** -- S3 backend with server-side encryption and DynamoDB locking
- **CloudFormation bootstrap** -- Backend infrastructure and IAM baseline provisioned via CF before Terraform

## Environments

| Environment | Region | Purpose |
|-------------|--------|---------|
| prod | us-east-1 | Production workloads |
| dev | us-east-1 | Development and testing |
| staging | us-east-1 | Pre-production validation |
| prod (secondary) | us-east-2 | Secondary region workloads |

## Getting Started

```bash
# Prerequisites
brew install terraform terragrunt

# Initialize and plan a specific component
cd cloud-infrastructure/us-east-1/network/vpc
terragrunt init
terragrunt plan

# Apply changes
terragrunt apply

# Apply all infrastructure in a region
cd cloud-infrastructure/us-east-1
terragrunt run-all plan
terragrunt run-all apply
```

## CI/CD Pipeline

The GitHub Actions workflow handles automated deployments:

1. **Plan** -- Runs `terragrunt plan` on pull requests for changed components
2. **Apply** -- Runs `terragrunt apply` on merge to main
3. **Auth** -- Uses OIDC federation to assume the deploy role (no stored credentials)

## License

MIT
