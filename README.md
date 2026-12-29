# AWS EC2 + Private RDS MySQL (Terraform)

Terraform project that provisions a private **Amazon RDS MySQL** database and an **Amazon EC2** client/bastion instance in the same VPC, preconfigured so you can SSH into EC2 and securely log in to RDS.

## Architecture

```mermaid
flowchart LR
    User["Your Machine (SSH)"] -->|"TCP 22 (allowed_ssh_cidr)"| EC2["EC2 Instance (Public Subnet, AL2023 + MariaDB CLI)"]
    EC2 -->|"TCP 3306 (EC2 Security Group only)"| RDS["RDS MySQL 8.0 (Private Subnets, No Public Access)"]
```

### Key Security Defaults
- **Private RDS:** `publicly_accessible = false` inside private subnets across 2 Availability Zones.
- **Least-Privilege Security Groups:** RDS accepts TCP `3306` **only** from the EC2 instance's security group; EC2 accepts SSH `22` only from `allowed_ssh_cidr`.
- **Encryption & IMDSv2:** RDS storage encryption is enabled (`gp3`) and EC2 enforces IMDSv2.
- **No Hardcoded Secrets:** `terraform.tfvars` and `*.pem` are excluded via `.gitignore`.

## Project Structure

```text
.
├── versions.tf                   # Terraform & provider constraints
├── variables.tf                  # Input variables
├── network.tf                    # VPC, IGW, public/private subnets, DB subnet group
├── security.tf                   # EC2 and RDS security groups
├── ec2.tf                        # EC2 instance (AL2023), key pair, user_data
├── rds.tf                        # Private RDS MySQL 8.0 instance
├── outputs.tf                    # IPs, endpoints, and ready-to-run login commands
├── terraform.tfvars.example      # Sample configuration
└── scripts/
    ├── connect-rds-via-ec2.sh    # Bash helper to SSH + open MySQL prompt
    └── connect-rds-via-ec2.ps1   # PowerShell helper to SSH + open MySQL prompt
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5`
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured (`aws configure`)

## Quick Start

1. **Create your local variables file:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
   Edit `terraform.tfvars` and set:
   - `allowed_ssh_cidr` to your public IP (e.g., `203.0.113.10/32`)
   - `db_password` to a strong password (or pass it via `TF_VAR_db_password`)

2. **Initialize and deploy:**
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
   > **Note:** Provisioning AWS resources (EC2 + RDS) may incur AWS charges outside the Free Tier.

3. **Log in to RDS from EC2:**

   **Option A — One-command helper script**
   - Bash / macOS / Linux:
     ```bash
     ./scripts/connect-rds-via-ec2.sh
     ```
   - Windows PowerShell:
     ```powershell
     .\scripts\connect-rds-via-ec2.ps1
     ```

   **Option B — Manual SSH + RDS login**
   ```bash
   # 1. SSH into EC2 (use the exact command from `terraform output ssh_command`)
   ssh -i ec2-rds-mysql-key.pem ec2-user@<EC2_PUBLIC_IP>

   # 2. On EC2, run the pre-installed helper script
   ./connect-rds.sh
   ```
   *(Or run `mysql -h <RDS_ENDPOINT> -P 3306 -u admin -p appdb` directly on EC2.)*

## Cleanup

Destroy all created AWS resources when finished to avoid ongoing charges:

```bash
terraform destroy
```
