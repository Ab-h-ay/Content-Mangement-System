# Deployment Guide — AWS EKS with Terraform

This guide covers provisioning an **EKS (Elastic Kubernetes Service)** cluster on AWS using Terraform,
pushing Docker images to **ECR (Elastic Container Registry)**, and deploying the CMS to Kubernetes.

> **Architecture summary**
> - Terraform creates: VPC → ECR repos → EKS cluster → Node group
> - GitHub Actions builds Docker images and pushes them to ECR
> - `kubectl apply` deploys the images to the EKS cluster
> - A Kubernetes `LoadBalancer` service exposes the frontend via an AWS ELB

---

## Prerequisites

Install all of these before starting:

| Tool | Minimum version | Install |
|------|----------------|---------|
| Terraform | ≥ 1.5 | https://developer.hashicorp.com/terraform/install |
| AWS CLI | v2 | https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html |
| kubectl | any recent | https://kubernetes.io/docs/tasks/tools/ |
| Docker | any recent | https://docs.docker.com/get-docker/ |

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

## Step 2 — Provision Infrastructure with Terraform

Terraform creates the VPC, ECR repos, EKS cluster, and worker nodes.

```bash
# Navigate to the terraform directory
cd terraform

# 1. Initialize — downloads the AWS provider plugin
terraform init

# 2. Plan — preview what will be created (no changes yet)
terraform plan

# 3. Apply — create all resources on AWS (~12–15 minutes for EKS)
terraform apply
# Type 'yes' when prompted
```

After `apply` completes, Terraform prints the outputs you need for the next steps:

```
cluster_name        = "cms-eks-cluster"
cluster_endpoint    = "https://..."
configure_kubectl   = "aws eks update-kubeconfig --region ap-south-1 --name cms-eks-cluster"
aws_account_id      = "123456789012"
ecr_backend_uri     = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-backend"
ecr_frontend_uri    = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-frontend"
ecr_login_command   = "aws ecr get-login-password ..."
```

> **Cost note**: EKS control plane costs ~$0.10/hour. Worker nodes (t3.small) cost ~$0.023/hour each.
> Approximately **$2.50/day** for 1 node. Always tear down when not in use.

---

## Step 3 — Configure kubectl

Run the command shown in the `configure_kubectl` output:

```bash
aws eks update-kubeconfig --region ap-south-1 --name cms-eks-cluster
```

Verify the cluster is reachable:
```bash
kubectl get nodes
# Should show 1 worker node in Ready state
```

---

## Step 4 — Build and Push Docker Images to ECR

```bash
# Authenticate Docker with ECR (run the ecr_login_command from Terraform output)
aws ecr get-login-password --region ap-south-1 | \
  docker login --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com

# Set your ECR URIs (use values from Terraform output)
BACKEND_IMAGE=<ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-backend:latest
FRONTEND_IMAGE=<ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-frontend:latest

# Build images
docker build -f docker/Dockerfile.backend  -t $BACKEND_IMAGE ./backend
docker build -f docker/Dockerfile.frontend -t $FRONTEND_IMAGE ./frontend

# Push to ECR
docker push $BACKEND_IMAGE
docker push $FRONTEND_IMAGE
```

---

## Step 5 — Deploy to Kubernetes

```bash
# Substitute ECR image URIs into the manifests, then apply
export BACKEND_IMAGE=<ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-backend:latest
export FRONTEND_IMAGE=<ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/cms-devops-frontend:latest

envsubst < kubernetes/backend-deployment.yaml  | kubectl apply -f -
envsubst < kubernetes/frontend-deployment.yaml | kubectl apply -f -
kubectl apply -f kubernetes/backend-service.yaml
kubectl apply -f kubernetes/frontend-service.yaml
```

Check the deployment:
```bash
kubectl get pods                # All pods should reach Running state
kubectl get deployments         # READY should show 1/1
kubectl get services            # Look for frontend EXTERNAL-IP
```

---

## Step 6 — Access the Application

The frontend service is type `LoadBalancer`. AWS creates an ELB — get its DNS name:

```bash
kubectl get service cms-frontend-service
# EXTERNAL-IP column shows the ELB DNS name (may take 1–2 min to appear)
```

| Service | URL |
|---------|-----|
| Frontend | `http://<ELB-DNS-NAME>` |
| Backend API | `http://<backend-pod-IP>:8000` (internal only) |
| Swagger Docs | via `kubectl port-forward` (see Troubleshooting) |

Login with: **admin / admin123**

---

## Step 7 — CI/CD via GitHub Actions (Automated Deployment)

After the initial manual setup, every push to `main` triggers an automated pipeline that:
1. Builds and tests the app
2. Pushes Docker images to ECR
3. Deploys to EKS automatically

**Add these GitHub Secrets** (Settings → Secrets and variables → Actions):

| Secret | Value |
|--------|-------|
| `AWS_ACCESS_KEY_ID` | Your IAM access key |
| `AWS_SECRET_ACCESS_KEY` | Your IAM secret key |
| `AWS_REGION` | `ap-south-1` |
| `EKS_CLUSTER_NAME` | `cms-eks-cluster` |

Push to `main` to trigger the full deploy pipeline.

---

## Step 8 — Tear Down (Avoid AWS Charges)

Delete Kubernetes resources first, then destroy Terraform infrastructure:

```bash
# Remove deployments and services from EKS
kubectl delete -f kubernetes/

# Destroy all AWS resources (VPC, ECR, EKS, nodes)
cd terraform
terraform destroy
# Type 'yes' when prompted
```

> **Important**: Empty the ECR repositories before `terraform destroy`, or deletion will fail.
> In AWS Console → ECR → select repo → Delete all images → then run `terraform destroy`.

---

## Architecture Created by Terraform

```
AWS Account (ap-south-1)
└── VPC (10.0.0.0/16)
    ├── Internet Gateway
    ├── Public Subnet A (10.0.1.0/24) — ap-south-1a
    ├── Public Subnet B (10.0.2.0/24) — ap-south-1b
    │
    ├── EKS Control Plane (AWS managed — no EC2 for this)
    │   └── Kubernetes API server, etcd, scheduler (all managed by AWS)
    │
    ├── EKS Node Group
    │   └── EC2 t3.small worker nodes (1–3 nodes, auto-scaling)
    │       ├── Pod: cms-backend  (port 8000, ClusterIP)
    │       └── Pod: cms-frontend (port 5173, LoadBalancer → ELB)
    │
    └── ECR Repositories
        ├── cms-devops-backend
        └── cms-devops-frontend
```

---

## Troubleshooting

**Pods stuck in `Pending` state?**
```bash
kubectl describe pod <pod-name>
# Look for "Events" at the bottom — usually image pull failure or resource limits
```

**Image pull error (`ImagePullBackOff`)?**
- Make sure you pushed the image to ECR before deploying
- Verify the node IAM role has `AmazonEC2ContainerRegistryReadOnly` policy attached
```bash
kubectl describe pod <pod-name> | grep -A5 Events
```

**Access Swagger docs from local machine:**
```bash
kubectl port-forward deployment/cms-backend 8000:8000
# Open http://localhost:8000/docs in your browser
```

**`envsubst` not found on macOS/Linux?**
```bash
# macOS:
brew install gettext && brew link --force gettext

# Ubuntu/Debian:
sudo apt-get install -y gettext
```

**ELB DNS not appearing after `kubectl get service`?**
- Wait 2–3 minutes — AWS ELB provisioning takes time
- Check Events: `kubectl describe service cms-frontend-service`

