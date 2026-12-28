# Project 2 — AWS + Terraform rebuild of the 3-tier app (spec for Antigravity)

## Context
Project 1 (3-tier app on a hardened VPS — FastAPI + Postgres + Nginx in Docker
Compose, SSH/firewall/fail2ban hardened, GitHub Actions CI/CD with Trivy) is
done and marked complete on the Devops Trello board.

This project takes that same app's **infrastructure** — not its code/business
logic — and rebuilds it on AWS, fully automated with Terraform. This is
tracked on Trello as "Project 1 — App on AWS with Terraform + CI/CD +
CloudWatch alarms" (older Ch.13 numbering; in practice it is project #2 in the
build sequence). It sits in the "Phase 2 · Cloud core (Feb – May 2027)" list,
due 30 Apr 2027.

Right after this, a smaller linked project — "Project 2 — ClickOps →
Terraform migration case study" — gets built (see bottom of this file).

## Why this architecture (market research backing)
A 9-job LinkedIn job-tally (27 Nov 2026) found "3-tier app + Terraform +
multi-env CI/CD" was the #1 most-demanded pattern — present in 9 of 9 jobs
read. Terraform appeared in 8/9, AWS in 6/9, CI/CD in 9/9. Upwork Terraform
work pays $25–75/hr; DevOps generalist $40–100/hr. This is why the
architecture below is VPC + RDS + EC2/ECS, not a serverless/Lambda rebuild —
Lambda is deliberately scoped OUT of this project (see "Explicitly out of
scope" below) because it wasn't the demand pattern found, and because a
"3-tier" app by definition needs permanently-running layers, which is a
different style from event-driven Lambda functions.

## Architecture (what to build)
- **VPC** with public + private subnets
- **RDS Postgres** in a private subnet (not public-facing)
- **App** running on **EC2 or ECS** (pick one; ECS Fargate is the simpler/more
  "modern" choice for a portfolio piece, EC2 is cheaper to reason about for a
  student budget — decide based on AWS free-tier/student-credit limits)
- One `terraform apply` builds all of the above end to end
- One `git push` triggers a deploy
- CloudWatch alarms fire on real conditions (not just configured and ignored)
- README documents the monthly cost

## Explicitly OUT of scope for this project
- **No Lambda for the backend.** Lambda is event-driven/serverless and is a
  different architectural style from an always-on 3-tier app. Lambda shows up
  later, narrowly, in Project 4 (an auto-isolation function triggered by a
  GuardDuty finding) — not here.
- **No S3 as a database.** S3 is object storage only (files/images), never a
  substitute for RDS. Relational data stays in RDS.
- **No Kubernetes.** K8s is Project 3 (GitOps + Prometheus/Grafana/Loki, June
  2027). Don't fold K8s into this project.

## Definition of done
1. `terraform apply` builds: VPC (public + private subnets), RDS Postgres in
   the private subnet, app on EC2/ECS — in one run.
2. Remote state in S3 with locking, no secrets committed to git (use SSM
   Parameter Store or Secrets Manager).
3. GitHub Actions pipeline: lint → test → build image → deploy on push, using
   an OIDC role (no long-lived AWS access keys in CI).
4. DevSecOps gates in the pipeline, build fails on high findings:
   - Semgrep (SAST)
   - Trivy (dependency + image scanning)
   - gitleaks (secret scanning)
   - OWASP ZAP baseline (DAST)
5. CloudWatch alarms: CPU, 5xx error rate, DB connections — plus an AWS
   Budgets alert at $5.
6. README includes: architecture diagram, monthly cost estimate, and
   `terraform destroy` instructions.

## Recruiter-proof checklist (repo artifacts to produce)
- [ ] `docs/well-architected-review.md` (AWS Well-Architected Security Pillar)
- [ ] Remote state with locking + KMS encryption
- [ ] IaC scan (Trivy/Checkov) wired into CI, SARIF output in the GitHub
      Security tab
- [ ] `docs/ssdf-mapping.md` (NIST SSDF SP 800-218 mapping)
- [ ] CycloneDX SBOM published as a release asset + `cosign verify` command
      documented in the README
- [ ] OWASP ZAP baseline report committed to the repo
- [ ] Monthly cost note in the README
- [ ] Community action: a talk ("AWS Well-Architected security on a student
      budget") at an AWS user/student group, OR a first contribution to
      OWASP ZAP (good-first-issue label: IdealFirstBug)
- [ ] Post: 1 LinkedIn + 1 X post once the write-up is live

## Standards to apply
AWS Well-Architected Security Pillar, CIS AWS Foundations, NIST SSDF SP
800-218, SLSA provenance, OWASP ZAP, CycloneDX SBOM, Sigstore cosign,
gitleaks, Semgrep.

## Budget / safety rules
- Set the $5 AWS Budgets alert **before** building anything else.
- Run `terraform destroy` after every work session to avoid surprise billing.

---

# Follow-on project: "Project 2 — ClickOps → Terraform migration case study"

Build this right after the above is done, same Phase 2 window.

**What it is:** a deliberately different exercise from the project above —
not a continuation of the same infra.
1. Build some piece of AWS infrastructure **by hand in the AWS Console**
   (ClickOps — no Terraform at this stage).
2. Then run `terraform import` to bring that same infrastructure under
   Terraform management, and refactor it into clean modules.
3. Write it up as a **before/after case study**.

**Why it exists:** this mirrors a real, commonly-paid freelance task — small
companies with manually-built AWS setups paying someone to bring it under
Infrastructure-as-Code. It's a portfolio piece that maps directly to a
recurring Upwork job type, not just a technical exercise.

**Deliverable:** a short before/after write-up (what existed in ClickOps form,
what the Terraform-managed version looks like, what changed) alongside the
imported/refactored Terraform code.
