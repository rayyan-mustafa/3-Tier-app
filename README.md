# 3-Tier Secure App on AWS (Terraform + DevSecOps CI/CD)

Automated AWS rebuild of a 3-tier **FastAPI + PostgreSQL** task manager app using **Terraform** modular Infrastructure-as-Code, **GitHub Actions OIDC** (zero long-lived AWS keys), **CloudWatch alarms**, and a full **DevSecOps** security pipeline.

---

## Architecture

```mermaid
flowchart LR
    User([Internet User]) -->|HTTP :80| ALB[Application Load Balancer\nPublic Subnets - 2 AZs]
    ALB -->|HTTP :8000| EC2[EC2 t3.micro\nFastAPI Docker Container\nNon-root appuser]
    EC2 -->|TCP :5432| RDS[(RDS Postgres 16\nPrivate Subnets - 2 AZs\nEncrypted, No Public IP)]
    EC2 -.->|IAM Role / IMDSv2| ECR[Amazon ECR\nImmutable + Scan on Push]
    EC2 -.->|SecureString| SSM[SSM Parameter Store\nDB Password]
    GHA[GitHub Actions\nOIDC Role] -->|Push & Sign| ECR
    GHA -->|SSM Run Command| EC2
    ALB & EC2 & RDS --> CW[CloudWatch Alarms\nCPU / 5xx / DB Conns]
```

### AWS Resource Mapping (from Project 1 Docker Compose)
| Tier | Project 1 (Hardened VPS) | Project 2 (AWS + Terraform) |
| :--- | :--- | :--- |
| **Tier 1 — Entry / Proxy** | Nginx container | Application Load Balancer (ALB) |
| **Tier 2 — App Server** | FastAPI container | EC2 (`t3.micro`) running FastAPI from ECR |
| **Tier 3 — Database** | Postgres container | RDS Postgres 16 (`db.t3.micro`) in private subnets |

---

## Repository Structure

```text
.
├── .github/workflows/
│   ├── ci.yml                 # Gitleaks, Semgrep, Trivy IaC (SARIF), Pytest, Trivy Deps
│   └── cd.yml                 # OIDC, ECR push, Trivy Image, CycloneDX SBOM, Cosign, SSM deploy, ZAP
├── app/                       # FastAPI app, SQLAlchemy models, pytest suite, hardened Dockerfile
├── docs/
│   ├── well-architected-review.md   # AWS Well-Architected Security Pillar review
│   └── ssdf-mapping.md              # NIST SSDF SP 800-218 control mapping
└── terraform/
    ├── bootstrap/             # Remote state S3 (KMS + versioning) + DynamoDB lock table
    ├── envs/dev/              # Root environment wiring all modules together
    └── modules/
        ├── vpc/               # VPC (10.0.0.0/16), 2 public + 2 private subnets, IGW, route tables
        ├── compute/           # ECR, ALB, EC2 (IMDSv2, encrypted disk), IAM Instance Profile
        ├── rds/               # Private RDS Postgres 16 + random password in SSM Parameter Store
        ├── monitoring/        # CloudWatch Alarms (CPU, ALB 5xx, RDS connections)
        └── github_oidc/       # GitHub Actions OIDC provider + least-privilege IAM role
```

---

## DevSecOps Gates

- **CI (`ci.yml`, runs on pushes and pull requests to `main`):**
  - **Secrets:** `Gitleaks`
  - **SAST:** `Semgrep` (`ERROR` severity on `app/`, caught and fixed container running as `root`)
  - **IaC Scan:** `Trivy config` on `terraform/` (`HIGH`/`CRITICAL`, `exit-code: 1`) with **SARIF** uploaded to the GitHub Security tab
  - **Unit Tests & Dependencies:** `pytest` and `Trivy fs` on `app/` (`HIGH`/`CRITICAL`, `exit-code: 1`)
- **CD (`cd.yml`, runs only on pushes to `main`; does not wait for `ci.yml`):**
  - **Image Build & Scan:** Builds and pushes the image to ECR, then runs `Trivy image` (`HIGH`/`CRITICAL`, `ignore-unfixed: true`, `exit-code: 1`) to stop deployment on fixable findings
  - **SBOM:** `CycloneDX` JSON generated and uploaded as a workflow artifact (`cyclonedx-sbom`)
  - **Image Signing:** `Sigstore Cosign` keyless signing
  - **Deploy:** Deploys to EC2 via AWS SSM and waits for the ALB `/health` check
  - **DAST:** `OWASP ZAP` baseline scan against `/health` only (`fail_action: false`, never fails the build)

### Verify Signed Container Image (`cosign verify`)
```bash
cosign verify \
  --certificate-identity-regexp="https://github.com/rayyan-mustafa/aws-terraform-devsecops-3tier/.github/workflows/cd.yml@refs/heads/main" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  855750757811.dkr.ecr.us-east-1.amazonaws.com/3tier-app-dev-app:<IMAGE_TAG>
```

---

## Monthly Cost Estimate

| Service | Configuration | Est. Monthly Cost (if left running 24/7) |
| :--- | :--- | :--- |
| **EC2** | `t3.micro` (750 hrs/mo Free Tier) | \$0.00 (Free Tier) / ~\$7.50 after |
| **RDS Postgres** | `db.t3.micro`, 20 GB gp2 (Free Tier) | \$0.00 (Free Tier) / ~\$13.00 after |
| **Application Load Balancer** | 1 ALB, minimal LCU | ~\$16.00 (~\$0.022/hr) |
| **ECR / S3 / DynamoDB / SSM** | < 1 GB storage, pay-per-request | ~\$0.00–\$1.00 |
| **KMS** | 1 customer-managed key | \$1.00 |
| **Total** | **Student Budget Strategy** | **~\$0.05/session** (destroy after each session) |

> **Cost Guardrail:** An AWS Budgets alert is configured before provisioning resources, and `terraform destroy` is run after every work session.

---

## Quick Start & Teardown

### Deploy Infrastructure
```powershell
cd terraform/bootstrap
terraform init
terraform apply

cd ../envs/dev
terraform init
terraform apply
```

### Tear Down (Avoid Billing)
```powershell
cd terraform/envs/dev
terraform destroy
```

---

## Documentation & Compliance
- [AWS Well-Architected Security Pillar Review](docs/well-architected-review.md)
- [NIST SSDF SP 800-218 Control Mapping](docs/ssdf-mapping.md)
