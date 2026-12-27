# LinkedIn & X Post Drafts — 3-Tier Secure App on AWS (Terraform + DevSecOps)

## LinkedIn Post Draft

Most beginner cloud projects stop at *"it works on my laptop."* For Project 2 of my DevOps roadmap, I rebuilt my 3-tier **FastAPI + PostgreSQL** app on **AWS** from scratch using **modular Terraform** and a **DevSecOps CI/CD pipeline** — on a student budget (with a \$1 AWS Budgets safety alert).

Here's what one `terraform apply` builds (36 resources across 5 modules):
- **VPC** across 2 Availability Zones (public subnets for ALB, private subnets for RDS)
- **Tier 1:** Application Load Balancer (health checks on `/health`, invalid headers dropped)
- **Tier 2:** EC2 (`t3.micro`) running the FastAPI container (IMDSv2 enforced, encrypted disk, no SSH port 22 — access via SSM Session Manager)
- **Tier 3:** RDS Postgres 16 in private subnets (`publicly_accessible = false`, encrypted storage, random password stored in SSM Parameter Store)
- **Monitoring:** CloudWatch alarms for EC2 CPU, ALB 5xx errors, and RDS connections
- **Remote State:** S3 bucket (versioned, KMS-encrypted, public access blocked) + DynamoDB state locking

And every Pull Request runs **automated DevSecOps gates** that fail on High/Critical findings:
- **Gitleaks** (secret scanning)
- **Semgrep** (SAST — caught my Dockerfile running as `root`, fixed with non-root `USER appuser`)
- **Trivy IaC** (caught mutable ECR tags, auto-assigned public IPs, and unrestricted egress — SARIF uploaded straight to the GitHub Security tab)
- **Pytest + Trivy dependency scan**
- **AWS OIDC** in GitHub Actions (zero long-lived AWS access keys in GitHub Secrets)
- **CycloneDX SBOM + Sigstore Cosign** keyless image signing + **OWASP ZAP** baseline DAST in CD

I also documented the security trade-offs honestly for a student budget in:
- `docs/well-architected-review.md` (AWS Well-Architected Security Pillar)
- `docs/ssdf-mapping.md` (NIST SSDF SP 800-218)

After every work session: `terraform destroy` — keeping my learning bill near **\$0.00**.

Repo: https://github.com/rayyan-mustafa/3-Tier-app

What's next? Bringing ClickOps infrastructure under Terraform with `terraform import` and writing up the before/after case study.

#DevOps #AWS #Terraform #DevSecOps #CloudSecurity #GitHubActions #InfrastructureAsCode

---

## X (Twitter) Thread Draft

**Tweet 1/3**
Rebuilt my 3-tier FastAPI + Postgres app on AWS with modular Terraform (36 resources, 5 modules, one `terraform apply`).

Student budget rule: \$1 AWS Budgets alert first, `terraform destroy` after every session. 🧵

**Tweet 2/3**
Every PR runs blocking DevSecOps gates:
- Gitleaks (secrets)
- Semgrep SAST (caught my container running as root)
- Trivy IaC → SARIF to GitHub Security tab
- Pytest + Trivy deps
- CD: AWS OIDC (no static keys), ECR immutable tags, CycloneDX SBOM, Cosign keyless signing, OWASP ZAP DAST

**Tweet 3/3**
Also wrote:
- AWS Well-Architected Security Pillar review
- NIST SSDF SP 800-218 mapping
- Honest student-budget trade-offs vs. production

Repo: https://github.com/rayyan-mustafa/3-Tier-app
#AWS #Terraform #DevSecOps #DevOps

---

## Screenshots to Include in Your Post
1. **GitHub Actions PR #1 — All 4 CI Checks Green** (`https://github.com/rayyan-mustafa/3-Tier-app/actions/runs/52185491440`)
2. **GitHub Security → Code Scanning tab** (Trivy IaC SARIF upload)
3. **Terminal output:** `Apply complete! Resources: 36 added, 0 changed, 0 destroyed.` + `Destroy complete! Resources: 36 destroyed.`
4. **Live App Demo** (once PR #1 is merged & CD runs): `http://<alb_url>/health` returning `{"status":"ok"}` and `/docs` Swagger UI showing `POST /tasks` and `GET /tasks`
