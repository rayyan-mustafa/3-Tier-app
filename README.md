# 3-Tier Secure Web Application on Hardened Azure VPS

![CI Pipeline](https://github.com/rayyan-mustafa/3-Tier-app/actions/workflows/ci.yml/badge.svg)
![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?logo=fastapi&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?logo=nginx&logoColor=white)
![TLS](https://img.shields.io/badge/TLS-Let's%20Encrypt-003A70?logo=letsencrypt&logoColor=white)

A production-style **3-tier web application** (Nginx + FastAPI + PostgreSQL) deployed on a hardened **Ubuntu 24.04 Azure VM** with automated **CI/CD**, **Trivy container vulnerability scanning**, and **Let's Encrypt HTTPS**.

**Live Endpoints:**
- Health Check: `https://rayyan-3tier.duckdns.org/health`
- Interactive API Docs: `https://rayyan-3tier.duckdns.org/docs`

---

## Architecture

```mermaid
flowchart LR
    Client["Client (HTTPS :443)"] --> NSG["Azure NSG + UFW Firewall"]
    NSG --> Nginx["Tier 1: Nginx (TLS Termination & Reverse Proxy)"]
    Nginx -->|"appnet (internal)"| FastAPI["Tier 2: FastAPI + Uvicorn (:8000)"]
    FastAPI -->|"appnet (internal)"| Postgres["Tier 3: PostgreSQL 16 (:5432)"]
    Postgres --> Volume[("pgdata Volume")]
```

---

## Security & Hardening Highlights

- **Network Isolation:** Only ports `22` (SSH), `80` (HTTP→HTTPS redirect), and `443` (HTTPS) are exposed via **Azure NSG** and **UFW**. FastAPI (`8000`) and PostgreSQL (`5432`) are isolated inside the private `appnet` Docker network.
- **Host Hardening:** Key-only SSH authentication, `fail2ban` brute-force protection, and `unattended-upgrades` for automatic security patches.
- **Container Security:** Multi-stage `Dockerfile` (`python:3.12-slim`) for minimal attack surface, plus **Trivy** scanning in CI that blocks `HIGH` and `CRITICAL` CVEs.
- **Secrets Management:** `.env` files are excluded via `.gitignore`; deployment credentials are stored in **GitHub Secrets**.
- **TLS / HTTPS:** Automated Let's Encrypt certificates via Certbot with HTTP-to-HTTPS (`301`) redirection.

---

## CI/CD Pipeline

| Workflow | Trigger | Actions |
| :--- | :--- | :--- |
| **CI** ([ci.yml](.github/workflows/ci.yml)) | Push / PR to `main` | Runs `pytest` → Builds Docker image → Scans with **Trivy** → Pushes to **GHCR** |
| **CD** ([cd.yml](.github/workflows/cd.yml)) | After CI succeeds on `main` | SSHs into Azure VM → Pulls latest `main` → Rebuilds & restarts containers |

---

## Quick Start (Local)

```bash
git clone https://github.com/rayyan-mustafa/3-Tier-app.git
cd 3-Tier-app
cp app/.env.example app/.env
docker compose up --build -d
```

Test locally:
- `http://localhost/health`
- `http://localhost/docs`

---

## API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/health` | Database connectivity & service health check |
| `POST` | `/tasks` | Create a new task (`{"title": "..."}`) |
| `GET` | `/tasks` | List all tasks |
| `GET` | `/tasks/{id}` | Retrieve a task by ID |
