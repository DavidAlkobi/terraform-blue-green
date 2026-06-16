# Terraform Blue-Green Deployment on AWS

This project provisions a simple blue-green deployment architecture on AWS using Terraform.

It creates:

- A VPC with public and private subnets
- An internet-facing Application Load Balancer
- Security groups for the load balancer and EC2 instances
- Blue and green EC2 instance groups
- Target groups for each environment
- Weighted traffic routing between blue and green deployments

## Architecture

Traffic reaches the public Application Load Balancer and is distributed between the blue and green target groups according to the `traffic_distribution` variable.

Supported traffic modes:

| Value | Blue | Green |
| --- | ---: | ---: |
| `blue` | 100% | 0% |
| `blue-90` | 90% | 10% |
| `split` | 50% | 50% |
| `green-90` | 10% | 90% |
| `green` | 0% | 100% |

Each EC2 instance runs a small Apache web server using `app.sh`, which writes the deployed version to the default web page.

## Prerequisites

- Terraform 1.14 or newer
- AWS credentials configured locally
- An AWS account with permissions to create VPC, EC2, security group, and load balancer resources

## Usage

Clone the repository, then initialize Terraform:

```bash
terraform init
```

Create a local variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` if needed, then review the plan:

```bash
terraform plan
```

Apply the infrastructure:

```bash
terraform apply
```

After the apply completes, Terraform outputs the load balancer DNS name and URL.

To shift traffic, change `traffic_distribution` in `terraform.tfvars` and run:

```bash
terraform apply
```

## Cleanup

Destroy the resources when finished:

```bash
terraform destroy
```

## Important Notes

- Do not commit `terraform.tfstate`, `terraform.tfvars`, or `.terraform/`.
- This project creates AWS resources that may incur cost.
- The default region is `us-east-1`.
