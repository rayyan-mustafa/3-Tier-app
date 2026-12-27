# 3-Day Launch Kit — AWS + Terraform Rebuild (LinkedIn & X)

Visual style matches `D:\DEVOPS\Projects\post\DevOps_3Tier_Carousel.pdf`:
- Background: `#0d1117` (dark slate)
- Accent: `#3fb950` / `#2dd4bf` (mint green bar, eyebrows, numbers)
- Cards: `#161b22` with subtle border
- Footer: `rayyan-mustafa` (bottom-left) · `N / 8` (bottom-right)

---

## Tue 27 Apr — Day 1: "It's alive" video drop

### LinkedIn (7–9 PM PKT)
- **Format:** Native video upload (`.mp4`), max ~60 sec, captions burned in (or auto-captions ON).
- **Cut:**
  1. `0:00–0:45`: Terminal running `terraform apply` (sped up 2–3×) showing VPC, ALB, EC2, RDS, CloudWatch, OIDC resources creating.
  2. `0:45–0:50`: `Apply complete! Resources: 36 added, 0 changed, 0 destroyed.`
  3. `0:50–1:00`: Browser / `curl` hitting `http://<alb_url>/health` → `{"status":"ok"}` + `GET /tasks`.
- **Caption (no links!):**
  ```text
  One command. Entire AWS stack.

  VPC + private RDS Postgres + EC2/ALB + GitHub Actions OIDC + CloudWatch alarms — built from scratch with modular Terraform.

  Full write-up kal.
  ```

### X (same day)
- **Format:** Native 60-sec screen recording (no YouTube link).
- **Tweet:**
  ```text
  terraform apply → full AWS stack live. VPC, RDS, EC2, ALB, CloudWatch alarms.

  🧵 details tomorrow.
  ```

---

## Wed 28 Apr — Day 2: Carousel / write-up (the meat)

### LinkedIn (7–9 PM PKT)
- **Format:** 8-slide PDF carousel (matching `DevOps_3Tier_Carousel.pdf`).
- **Caption (outside carousel, short):**
  ```text
  Project 1 done: one `terraform apply` builds my entire 3-tier AWS stack — with blocking DevSecOps gates on every PR.

  Repo + full breakdown in the carousel 👆
  ```

#### 8-Slide Carousel Copy (Matches Your Dark-Mode Template)
1. **Slide 1 — Title (`1 / 8`)**
   - Eyebrow: `DEVOPS · AWS · TERRAFORM`
   - Heading: **Project 1 done: one terraform apply builds my whole stack.**
   - Sub: `3-tier FastAPI + Postgres rebuilt on AWS with modular Terraform, OIDC CI/CD, and blocking security gates — on a student budget.`
   - Footer cue: `swipe to see how it's built →`

2. **Slide 2 — Problem / Context (`2 / 8`)**
   - Eyebrow: `THE REBUILD`
   - Heading: **From Hardened VPS → AWS**
   - Sub: `Same FastAPI + Postgres app. Completely automated cloud infrastructure.`
   - Cards: `Tier 1: Nginx → ALB` | `Tier 2: Container → EC2 (SSM)` | `Tier 3: Postgres → Private RDS`

3. **Slide 3 — Architecture (`3 / 8`)**
   - Eyebrow: `INFRASTRUCTURE`
   - Heading: **3-Tier AWS Architecture**
   - Diagram: `Internet → ALB (Public Subnets, 2 AZs) → EC2 t3.micro (No SSH, IMDSv2) → RDS Postgres 16 (Private Subnets, Encrypted)`
   - Bottom row: `36 resources` · `5 modules` · `0 static CI keys`

4. **Slide 4 — CI/CD Flow (`4 / 8`)**
   - Eyebrow: `AUTOMATION`
   - Heading: **CI/CD Pipeline (OIDC)**
   - List:
     - `01` `git push` → PR triggers **ci.yml**
     - `02` **Gitleaks** + **Semgrep SAST** + **Pytest**
     - `03` **Trivy IaC** → SARIF to GitHub Security tab
     - `04` Merge → **AWS OIDC** pushes to **ECR**
     - `05` **Cosign** signs image → **SSM** deploys to EC2

5. **Slide 5 — Security / DevSecOps Gates (`5 / 8`)**
   - Eyebrow: `DEVSECOPS`
   - Heading: **The Gates That Fail the Build**
   - Flow: `PR / Push → Gitleaks · Semgrep · Trivy · ZAP`
   - Split box:
     - `✗ HIGH / CRITICAL`: Build fails. Nothing deploys.
     - `✓ CLEAN`: CycloneDX SBOM + Cosign sign + SSM deploy.
   - Callout: `No human has to remember to check for secrets, CVEs, or root containers.`

6. **Slide 6 — Monthly Cost Transparency (`6 / 8`)**
   - Eyebrow: `BUDGET`
   - Heading: **Student-Budget Cost Note**
   - Cards:
     - `\$1` AWS Budgets safety alert set *first*
     - `~\$16/mo` ALB if left running 24/7 (EC2 & RDS Free Tier)
     - `~\$0.05` Per work session with `terraform destroy`
   - Bottom note: `Trade-offs documented honestly in docs/well-architected-review.md`

7. **Slide 7 — What Broke / What I Learned (`7 / 8`)**
   - Eyebrow: `LESSONS LEARNED`
   - Heading: **What Broke on Run #1**
   - List:
     - `01` RDS rejected names starting with a digit (`3tier-...` → `pg-3tier-...`)
     - `02` Semgrep caught my Dockerfile running as `root` → switched to `appuser`
     - `03` Trivy SARIF failed on LOW/MED until `limit-severities-for-sarif: true`
     - `04` ALB health check pointed at `/` instead of `/health`

8. **Slide 8 — CTA (`8 / 8`)**
   - Eyebrow: `NEXT UP`
   - Heading: **Repo & full writeup in the comments.**
   - Pills: `#AWS` `#Terraform` `#DevSecOps` `#GitHubActions` `#CloudSecurity`
   - Question card: `Next up: Project 2 — importing hand-built ClickOps infra into Terraform.`

---

### X (same day — Thread, 4 tweets)
- **Tweet 1/4:**
  `Rebuilt my 3-tier FastAPI + Postgres app on AWS with modular Terraform (36 resources, 5 modules, one terraform apply). Repo: https://github.com/rayyan-mustafa/3-Tier-app 🧵` *(attach architecture diagram)*
- **Tweet 2/4:**
  `What broke on run #1:
  - RDS rejected identifier starting with "3"
  - Semgrep caught my container running as root
  - Trivy SARIF ignored HIGH,CRITICAL without limit-severities-for-sarif: true
  - ALB health check was / instead of /health`
- **Tweet 3/4:**
  `Cost + security gates:
  - \$1 AWS Budgets alert set first
  - ~\$0.05/session (terraform destroy after every run)
  - Blocking CI: Gitleaks, Semgrep, Trivy IaC (SARIF), Pytest, Trivy deps
  - CD: OIDC (zero static keys), CycloneDX SBOM, Cosign, OWASP ZAP`
- **Tweet 4/4:**
  `Also mapped controls to:
  - AWS Well-Architected Security Pillar
  - NIST SSDF SP 800-218
  Next: building an AWS setup by hand on purpose, then importing it into Terraform.`

---

## Thu 29 Apr — Day 3: Teaser + engagement day

### LinkedIn (short text only — no link, no image)
```text
Next: I'm going to build an AWS setup by hand on purpose, then import it into Terraform.

Here's why companies actually pay for this: most teams already have messy ClickOps infrastructure running in production, and bringing it safely under IaC without breaking anything is a real, high-demand skill.
```

### X (same day)
```text
Next: building an AWS setup by hand on purpose, then importing it into Terraform. Here's why.
```
- **Reply day:** Leave 5 thoughtful, specific replies on real DevOps/cloud posts (no generic "nice!").
