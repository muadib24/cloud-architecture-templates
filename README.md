# Cloud Architecture Templates

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-Modules-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/)
[![Azure](https://img.shields.io/badge/Azure-Modules-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![GCP](https://img.shields.io/badge/GCP-Modules-4285F4?logo=googlecloud&logoColor=white)](https://cloud.google.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Production-ready Terraform modules for multicloud infrastructure.**

Built and maintained by [Javier Colladon](https://linkedin.com/in/javiercolladon) — Cloud Architect & Consultant with experience at AWS, Orange Business, and Huawei, specializing in multicloud strategy, FinOps, and enterprise architecture.

---

## Features

- **AWS Secure VPC** — Multi-AZ networking with public, private, and database subnets, NAT Gateway, Flow Logs, and NACLs
- **AWS ECS Fargate** — Serverless container platform with ALB, auto-scaling, Container Insights, and least-privilege IAM
- **Azure Landing Zone** — Enterprise-ready foundation with VNet, NSGs, Key Vault, Monitor workspace, and diagnostics storage
- **GKE Autopilot** — Fully managed Kubernetes with private networking, Workload Identity, and Binary Authorization
- **FinOps Alerts** — Cross-cloud cost monitoring with budget alarms, anomaly detection, and SNS notifications
- **Consistent tagging** across all modules for cost allocation and governance

## Directory Structure

```
cloud-architecture-templates/
├── aws/
│   ├── vpc-secure/          # Secure multi-AZ VPC with Flow Logs
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── ecs-fargate/         # ECS Fargate with ALB and auto-scaling
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── azure/
│   └── landing-zone/        # Azure enterprise landing zone
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── gcp/
│   └── gke-autopilot/       # GKE Autopilot private cluster
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── modules/
│   └── finops-alerts/       # Cross-cloud FinOps alerting
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── examples/
│   └── multi-account-aws/   # Full-stack AWS example
│       └── main.tf
├── .gitignore
└── README.md
```

## Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.5
- Cloud provider CLI configured with appropriate credentials:
  - AWS: `aws configure` or environment variables
  - Azure: `az login`
  - GCP: `gcloud auth application-default login`

### Usage

Reference modules directly from this repository:

```hcl
module "vpc" {
  source = "github.com/javiercolladon/cloud-architecture-templates//aws/vpc-secure"

  project_name     = "my-project"
  environment      = "production"
  vpc_cidr         = "10.0.0.0/16"
  availability_zones = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
}

module "ecs" {
  source = "github.com/javiercolladon/cloud-architecture-templates//aws/ecs-fargate"

  project_name    = "my-project"
  environment     = "production"
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnet_ids
  public_subnets  = module.vpc.public_subnet_ids
  container_image = "nginx:latest"
}
```

Or clone locally:

```bash
git clone https://github.com/javiercolladon/cloud-architecture-templates.git
cd cloud-architecture-templates/aws/vpc-secure
terraform init
terraform plan -var="project_name=demo"
terraform apply
```

## Module Reference

| Module | Provider | Description |
|--------|----------|-------------|
| `aws/vpc-secure` | AWS | Multi-AZ VPC with public, private, and database subnets |
| `aws/ecs-fargate` | AWS | ECS Fargate cluster with ALB and auto-scaling |
| `azure/landing-zone` | Azure | Enterprise landing zone with networking and security |
| `gcp/gke-autopilot` | GCP | GKE Autopilot with private networking |
| `modules/finops-alerts` | AWS | Budget alarms and cost anomaly detection |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-module`)
3. Ensure your Terraform code passes validation:
   ```bash
   terraform fmt -check -recursive
   terraform validate
   ```
4. Add appropriate variables, outputs, and documentation
5. Submit a pull request with a clear description of the changes

### Code Standards

- Use `snake_case` for all resource names and variables
- Include `description` on every variable and output
- Apply consistent tagging via `local.common_tags`
- Pin provider versions to minor releases
- Include sensible defaults where possible

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

*Built with real-world patterns from enterprise cloud deployments across AWS, Azure, and GCP.*
