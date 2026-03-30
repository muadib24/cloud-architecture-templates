terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "my-terraform-state"
    key            = "multi-account-aws/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# ------------------------------------------------------------------------------
# Variables
# ------------------------------------------------------------------------------

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "staging"
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "eu-west-1"
}

variable "container_image" {
  description = "Docker image for the application"
  type        = string
  default     = "nginx:alpine"
}

variable "monthly_budget" {
  description = "Monthly budget limit in USD"
  type        = number
  default     = 500
}

variable "alert_emails" {
  description = "Email addresses for cost and operational alerts"
  type        = list(string)
  default     = ["ops@example.com"]
}

# ------------------------------------------------------------------------------
# Networking — Secure VPC
# ------------------------------------------------------------------------------

module "vpc" {
  source = "../../aws/vpc-secure"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]

  public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnet_cidrs  = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
  database_subnet_cidrs = ["10.0.21.0/24", "10.0.22.0/24", "10.0.23.0/24"]

  single_nat_gateway      = var.environment != "production"
  enable_flow_logs        = true
  flow_log_retention_days = 14

  tags = {
    CostCenter = "engineering"
  }
}

# ------------------------------------------------------------------------------
# Compute — ECS Fargate
# ------------------------------------------------------------------------------

module "ecs" {
  source = "../../aws/ecs-fargate"

  project_name    = var.project_name
  environment     = var.environment
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnet_ids
  public_subnets  = module.vpc.public_subnet_ids

  container_name  = "webapp"
  container_image = var.container_image
  container_port  = 80

  task_cpu    = 512
  task_memory = 1024

  desired_count      = var.environment == "production" ? 3 : 1
  min_capacity       = 1
  max_capacity       = var.environment == "production" ? 20 : 5
  cpu_scaling_target = 70

  health_check_path  = "/health"
  log_retention_days = 30

  container_environment = [
    { name = "ENVIRONMENT", value = var.environment },
    { name = "AWS_REGION", value = var.aws_region }
  ]

  tags = {
    CostCenter = "engineering"
  }
}

# ------------------------------------------------------------------------------
# FinOps — Cost Alerts
# ------------------------------------------------------------------------------

module "finops" {
  source = "../../modules/finops-alerts"

  project_name          = var.project_name
  environment           = var.environment
  monthly_budget_amount = var.monthly_budget
  budget_currency       = "USD"
  notification_emails   = var.alert_emails

  budget_alert_thresholds = [50, 80, 100, 120]

  service_budgets = {
    ecs = {
      service_name = "Amazon Elastic Container Service"
      limit        = var.monthly_budget * 0.4
    }
    ec2 = {
      service_name = "Amazon Elastic Compute Cloud - Compute"
      limit        = var.monthly_budget * 0.3
    }
  }

  enable_anomaly_detection = true
  anomaly_detection_band   = 2

  tags = {
    CostCenter = "engineering"
  }
}

# ------------------------------------------------------------------------------
# Outputs
# ------------------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the deployed VPC"
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "DNS name of the application load balancer"
  value       = module.ecs.alb_dns_name
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs.cluster_name
}

output "cost_alert_topic_arn" {
  description = "ARN of the SNS topic for cost alerts"
  value       = module.finops.sns_topic_arn
}
