# NIST SSDF (SP 800-218) Control Mapping

**Project:** 3-Tier Secure App on AWS (`rayyan-mustafa/3-Tier-app`)  
This document maps concrete repository controls and CI/CD gates to the **NIST Secure Software Development Framework (SSDF) SP 800-218**.

| SSDF Practice | Task / Description | Implementation in This Repo |
| :--- | :--- | :--- |
| **PO.1** — Define Security Requirements | Establish security requirements for software & infra | Project spec defines zero secrets in Git, OIDC auth, non-root containers, encrypted state, and blocking HIGH/CRITICAL gates. |
| **PO.3** — Implement Supporting Toolchains | Use automated DevSecOps tools in CI/CD | GitHub Actions workflows: [ci.yml](../.github/workflows/ci.yml) and [cd.yml](../.github/workflows/cd.yml). |
| **PS.1** — Protect All Forms of Code | Enforce branch protection & secret prevention | `main` requires Pull Requests; `.gitignore` blocks keys/CSV/state; **Gitleaks** runs on every push/PR. |
| **PS.2** — Verify Software Integrity | Cryptographically sign artifacts & maintain provenance | **Sigstore Cosign** keyless signing (`cosign sign --yes`) + immutable ECR tags (`IMMUTABLE`). |
| **PS.3** — Archive & Protect Releases | Generate & retain bill of materials | **CycloneDX SBOM** (`sbom.cyclonedx.json`) generated on every CD build and archived as a workflow artifact. |
| **PW.1** — Design to Meet Security Requirements | Apply least privilege & defense-in-depth | VPC public/private subnets, ALB → EC2 → RDS security group chain, RDS `publicly_accessible = false`, IMDSv2 enforced, SSM Session Manager (no SSH). |
| **PW.6** — Configure Compilation/Build Securely | Harden container builds | Multi-stage `app/Dockerfile` running as non-root `USER appuser` (UID 1000). |
| **PW.7** — Review & Analyze Code | Automated static & IaC analysis | **Semgrep SAST** on `app/` + **Trivy IaC** (`config`) on `terraform/` with SARIF uploaded to GitHub Security tab. |
| **PW.8** — Test Executable Code | Automated unit & dynamic security testing | **Pytest** unit tests + **Trivy** dependency & container image scans + **OWASP ZAP** baseline DAST against the live ALB. |
| **RV.1** — Identify & Confirm Vulnerabilities | Continuous monitoring & scanning | ECR `scan_on_push = true` + CloudWatch alarms (EC2 CPU, ALB 5xx, RDS connections). |
| **RV.2** — Assess & Remediate Vulnerabilities | Fail builds on high-severity findings | All scanners configured with `exit-code: "1"` on `HIGH,CRITICAL` / `ERROR` (exceptions documented inline with `#trivy:ignore`). |
