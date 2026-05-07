# CMMC Level 2 — RSC-P Gen2 Azure Government Deployment

## Overview

This repository contains deployment scripts, configuration guides, and compliance tracking tools for deploying **Rubrik Security Cloud Private (RSC-P) Gen2** in **Azure Government**, aligned with **CMMC Level 2** (NIST SP 800-171 Rev 2).

**Tenant:** `yourtennant.onmicrosoft.us` (Azure Government)

All content is verified against official sources only:

| ID | Document | Version |
|----|----------|---------|
| [3] | Rubrik Security Cloud Private (Gen2) User Guide | 3.6.4 (755-0427-01 Rev A0, April 2026) |
| [4] | CMMC Assessment Guide Level 2 | Version 2.13 (September 2024) |

---

## Important Notes

> **No upgrade path** — There is no in-place upgrade from RSC-P Gen1 to Gen2, and migrating existing clusters from Gen1 to a Gen2 deployment is not supported. \[3\]

> **TLS v1.2 only** — RSC-P uses TLS v1.2 exclusively (not TLS 1.3). \[3\]

> **MFA is mandatory** — Multi-factor authentication is required, not optional. \[3\]

> **Standard V2 storage only** — Premium storage accounts are not supported for archival. \[3\]

---

## Prerequisites

### macOS Setup

```bash
# Install PowerShell Core
brew install powershell/tap/powershell

# Launch PowerShell and install the Azure module
pwsh -Command "Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force"
```

### Required Access

- Azure Government subscription with admin access
- RSC-P Gen2 console access with Administrator role
- Network access to Azure Government endpoints (validated by Script 02)

---

## Repository Structure

```
├── README.md                            ← This file
├── 01-connect-azure-gov.sh              ← Connect to Azure Government
├── 02-validate-endpoints.sh             ← Validate RSC-P required endpoints
├── 03-create-service-principal.sh       ← Create SP for RSC-P integration
├── 04-create-storage-account.sh         ← Create archival storage (Standard V2)
├── 05-create-key-vault.sh               ← Create Key Vault for encryption
├── 06-configure-sso.sh                  ← Guided SSO setup (SAML 2.0)
├── 07-configure-ip-allowlist.sh         ← IP Allowlist planning
├── 08-run-permission-validation.sh      ← Permission validation guide (6 workloads)
├── 09-generate-task-tracker.sh          ← Generate deployment task tracker (CSV)
├── 10-generate-evidence-tracker.sh      ← Generate CMMC evidence tracker (CSV)
├── 11-generate-validation-checklist.sh  ← Generate validation checklist (CSV)
├── 12-generate-readme.sh                ← Generate this README
└── evidence/                            ← Auto-created evidence directory
    ├── endpoint-validation-*.csv
    ├── sp-creation-record-*.csv
    ├── storage-config-*.csv
    ├── keyvault-config-*.csv
    ├── sso-config-checklist-*.csv
    ├── ip-allowlist-plan-*.csv
    └── permission-validation-tracker-*.csv
```

---

## Quick Start

```bash
# 1. Clone the repo
git clone <repo-url>
cd cmmc-l2-rscp-deployment

# 2. Make all scripts executable
chmod +x *.sh

# 3. Run the full sequence (see Deployment Order below)
./01-connect-azure-gov.sh
```

---

## Deployment Order

Execute scripts in the order below, following the RSC-P implementation workflow. \[3\]

### Phase 0: Planning

Complete these planning activities before running any scripts.

| Task | Reference |
|------|-----------|
| Define CMMC assessment scope (enterprise vs. enclave) | [4] 32 CFR § 170.19(c) |
| Understand RSC-P capabilities for Azure protection | [3] Phase 1 |
| Plan user and access management (RBAC, MFA) | [3] |
| Review required permissions (6 workloads) | [3] |
| Understand Azure policy restrictions | [3] |
| Identify assessment objects (specs, mechanisms, activities, individuals) | [4] |

### Phase 1: Azure Foundation

| Order | Script | Purpose | Where |
|-------|--------|---------|-------|
| 1 | `./01-connect-azure-gov.sh` | Connect to Azure Government | Terminal |
| 2 | `./02-validate-endpoints.sh` | Validate 9 required endpoints | Terminal |
| 3 | `./03-create-service-principal.sh` | Create SP for RSC-P | Terminal |
| 4 | `./04-create-storage-account.sh` | Create archival storage | Terminal |
| 5 | `./05-create-key-vault.sh` | Create Key Vault + RSA key | Terminal |
| 6 | Allowlist the Key Vault endpoint on CDM clusters | `vault-name.vault.azure.net` \[3\] | CDM/Cluster |

### Phase 2: RSC-P Cloud Account Setup

| Order | Action | Where |
|-------|--------|-------|
| 7 | Add Azure subscription to RSC-P (OAuth or manual) | RSC-P Console |
| 8 | Grant archiving permissions to SP | Azure Portal |
| 9 | `./08-run-permission-validation.sh` — validate all 6 workloads | Terminal + RSC-P |
| 10 | Remediate any missing permissions and re-validate | Azure + RSC-P |

> **Note \[3\]:** Permission validation scripts are strictly read-only and do not create, update, or delete any data in your Azure environment.

### Phase 3: Core Infrastructure

| Order | Action | Where |
|-------|--------|-------|
| 11 | Set up Exocompute on Azure | RSC-P Console |
| 12 | Set up Azure Storage Tiering | RSC-P Console |
| 13 | Configure data encryption (Key Vault) | RSC-P Console |
| 14 | Create archival location | RSC-P Console |
| 15 | Configure SLA Domain with archival policy | RSC-P Console |
| 16 | Verify no external lifecycle policies on archival storage | Azure Portal |

> ⚠️ **Critical Warning \[3\]:** Do not use lifecycle policies outside of RSC-P to move Azure archiving data to an offline storage tier. Rubrik requires all data and metadata to remain in an online tier unless Rubrik explicitly tiers the data. Moving data to an offline tier via third-party tools causes restore failures.

### Phase 4: Authentication & Access Control

| Order | Script / Action | Where |
|-------|-----------------|-------|
| 17 | `./06-configure-sso.sh` | Terminal (guided) + Azure Portal + RSC-P Console |
| 18 | `./07-configure-ip-allowlist.sh` | Terminal + RSC-P Console |
| 19 | Verify MFA enforcement | RSC-P Console |
| 20 | Test SSO end-to-end with MFA | Browser |

### Phase 5: Data Protection

| Order | Action | Where |
|-------|--------|-------|
| 21 | Assign SLA Domains to Azure VMs | RSC-P Console |
| 22 | Assign SLA Domains to Azure Blob Storage | RSC-P Console |
| 23 | Assign SLA Domains to Azure SQL Database | RSC-P Console |
| 24 | Assign SLA Domains to Azure SQL Managed Instance | RSC-P Console |
| 25 | Validate first successful backup for each workload | RSC-P Console |
| 26 | Execute test recovery for each workload | RSC-P Console |

### Phase 6: Evidence & Documentation

| Order | Script / Action | Output |
|-------|-----------------|--------|
| 27 | `./09-generate-task-tracker.sh` | CSV task tracker |
| 28 | `./10-generate-evidence-tracker.sh` | CSV evidence tracker |
| 29 | `./11-generate-validation-checklist.sh` | CSV validation checklist |
| 30 | Document RSC-P in System Security Plan (SSP) | SSP document |
| 31 | Create POA&M for any deficiencies | POA&M document |
| 32 | Collect evidence for all CMMC domains | `evidence/` directory |
| 33 | Prepare personnel for assessor interviews | Training |
| 34 | Conduct internal self-assessment | Assessment report |

---

## Supported Azure Workloads \[3\]

RSC-P Gen2 supports permission validation for the following workloads:

| Workload | Protection Type |
|----------|-----------------|
| Azure Virtual Machine and Managed Disk | Backup, recovery, replication |
| Exocompute on Azure | Scalable compute for indexing and file recovery |
| Azure Blob Storage | Backup and archival |
| Azure SQL Database | Database protection |
| Azure SQL Managed Instance | Managed instance protection |
| Cloud Native Archival | Long-term archival storage |

---

## Azure Government Endpoints Required \[3\]

All endpoints must be reachable on TCP 443:

| Endpoint | Purpose |
|----------|---------|
| `login.microsoftonline.us` | Azure AD Authentication |
| `graph.microsoft.us` | Microsoft Graph API |
| `graph.microsoftazure.us` | Azure Graph API |
| `management.usgovcloudapi.net` | Azure Resource Management |
| `*.cx.aks.containerservice.azure.us` | AKS Container Service |
| `mcr.microsoft.com` | Microsoft Container Registry |
| `*.data.mcr.microsoft.com` | MCR Data |
| `packages.microsoft.com` | Microsoft Packages |
| `acs-mirror.azureedge.net` | ACS Mirror |

---

## RSC-P Security Summary \[3\]

| Layer | Configuration |
|-------|---------------|
| **Transit Encryption** | TLS v1.2 only, HTTPS exclusively, strong ciphers with forward secrecy |
| **At-Rest Encryption** | AES-256, symmetric key, 256-bit, encrypted before disk write |
| **Authentication** | Mandatory MFA, strong passwords, SAML 2.0 SSO |
| **Access Control** | RBAC (custom + predefined roles), IP allowlist, least privilege |
| **Data Handling** | Metadata only — RSC-P never accesses actual protected data |
| **Web Security** | Protection against session hijacking, script insertion, CSRF |
| **Data Isolation** | Logically partitioned databases |
| **Cluster Auth** | Strong access key |

---

## CMMC Assessment Preparation \[4\]

Assessors use three methods to verify compliance:

| Method | What They Do | Your Preparation |
|--------|-------------|------------------|
| **Interview** | Ask personnel to explain processes | Train admins on RSC-P operations |
| **Examine** | Review documentation and artifacts | SSP, configs, logs, policies in `evidence/` |
| **Test** | Verify mechanisms work as documented | Live demos, recovery tests |

Certified Assessors will review information and evidence to verify that an OSC meets the stated assessment objectives for all requirements. \[4\]

---

## Evidence Directory

Scripts automatically export evidence to `./evidence/`. Evidence files include:

- Endpoint connectivity validation results
- Service Principal creation records
- Storage account configuration details
- Key Vault configuration details
- SSO configuration checklist
- IP Allowlist plan
- Permission validation tracker

---

## Contributing

When adding to this repository:

- Only include configurations verifiable against \[3\] or \[4\]
- Include source references in script comments
- Map each addition to the relevant CMMC domain(s)
- Ensure scripts export evidence to `./evidence/`

---

## Disclaimer

This repository is a reference implementation guide. Organizations should:

- Compare recommendations against their specific controls and requirements
- Confirm against the latest RSC-P documentation
- Engage qualified assessors for CMMC certification
- Validate all configurations in a test environment before production deployment