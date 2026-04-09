# Deployment Guide — AWS EC2 with Terraform

This guide covers provisioning AWS infrastructure with Terraform and deploying the CMS using Docker Compose.

---

## Prerequisites

Install these tools on your local machine before starting:

| Tool | Install |
|------|---------|
| Terraform ≥ 1.5 | https://developer.hashicorp.com/terraform/install |
| AWS CLI v2 | https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html |
| AWS Account | https://aws.amazon.com/free/ |

---

## Step 1 — Configure AWS Credentials

```bash
aws configure
```

Enter when prompted:
- **AWS Access Key ID** — from IAM → Users → Security credentials
- **AWS Secret Access Key** — same place
- **Default region** — `ap-south-1` (Mumbai) or your preferred region
- **Default output format** — `json`

Verify it works:
```bash
aws sts get-caller-identity
```

---

## Step 2 — Create an EC2 Key Pair (for SSH)

```bash
# Create key pair and save the private key
aws ec2 create-key-pair \
  --key-name cms-key \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/cms-key.pem

# Set correct permissions
chmod 400 ~/.ssh/cms-key.pem
```

---

## Step 3 — Run Terraform

```bash
# Navigate to terraform directory
cd terraform

# 1. Initialize — downloads AWS provider plugin
terraform init

# 2. Plan — preview what will be created (no changes made yet)
terraform plan -var="key_pair_name=cms-key"

# 3. Apply — create the actual resources on AWS
terraform apply -var="key_pair_name=cms-key"
# Type 'yes' when prompted
```

Terraform will output:
```
instance_public_ip  = "13.xx.xx.xx"
frontend_url        = "http://13.xx.xx.xx:5173"
backend_url         = "http://13.xx.xx.xx:8000"
swagger_docs_url    = "http://13.xx.xx.xx:8000/docs"
ssh_command         = "ssh -i ~/.ssh/cms-key.pem ec2-user@13.xx.xx.xx"
```

---

## Step 4 — Wait for Bootstrap to Complete

The EC2 instance runs a startup script that installs Docker and deploys the app.
This takes **3–5 minutes** after `terraform apply` finishes.

Check progress via SSH:
```bash
ssh -i ~/.ssh/cms-key.pem ec2-user@<YOUR_IP>

# Watch the deploy log
tail -f /var/log/cms-deploy.log

# Check running containers
docker ps
```

---

## Step 5 — Access the Application

Once containers are running:

| Service | URL |
|---------|-----|
| Frontend | http://\<YOUR_IP\>:5173 |
| Backend API | http://\<YOUR_IP\>:8000 |
| Swagger Docs | http://\<YOUR_IP\>:8000/docs |

Login: **admin / admin123**

---

## Step 6 — Tear Down (Save AWS Costs)

When you're done, destroy all resources to avoid charges:

```bash
cd terraform
terraform destroy -var="key_pair_name=cms-key"
# Type 'yes' when prompted
```

This deletes the EC2 instance, VPC, Security Group, and all associated resources.

---

## Optional — Use a tfvars file (avoids typing flags every time)

Create `terraform/terraform.tfvars` (already git-ignored):
```hcl
key_pair_name    = "cms-key"
aws_region       = "ap-south-1"
instance_type    = "t2.micro"
allowed_ssh_cidr = "YOUR.IP.ADDRESS/32"  # restrict SSH to your IP
```

Then run without flags:
```bash
terraform plan
terraform apply
```

---

## Architecture Created by Terraform

```
AWS Account
└── VPC (10.0.0.0/16)
    ├── Internet Gateway
    ├── Public Subnet (10.0.1.0/24)
    │   └── EC2 t2.micro (Amazon Linux 2023)
    │       ├── Docker → cms_backend  (port 8000)
    │       └── Docker → cms_frontend (port 5173)
    └── Security Group
        ├── Inbound: 22  (SSH)
        ├── Inbound: 80  (HTTP)
        ├── Inbound: 8000 (API)
        ├── Inbound: 5173 (Frontend)
        └── Outbound: ALL
```

---

## Troubleshooting

**Containers not running after 5 min?**
```bash
ssh -i ~/.ssh/cms-key.pem ec2-user@<IP>
sudo cat /var/log/cloud-init-output.log   # full bootstrap log
docker ps -a                               # show all containers incl. stopped
docker logs cms_backend                    # backend logs
```

**Port not accessible?**
- Check Security Group inbound rules in AWS Console
- Ensure the instance is in a public subnet with an Internet Gateway

**"Permission denied" on SSH?**
```bash
chmod 400 ~/.ssh/cms-key.pem
```
