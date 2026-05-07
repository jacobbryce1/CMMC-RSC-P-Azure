#!/bin/bash

#
# Script 09: Generate Deployment Task Tracker (CSV)
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates sequenced task tracker with dependencies and sign-off columns
# Sources: [3] RSC-P User Guide, [4] CMMC Assessment Guide Level 2
#
# Usage: chmod +x 09-generate-task-tracker.sh && ./09-generate-task-tracker.sh
#

set -euo pipefail

OUTPUT_FILE="./CMMC-L2-TaskTracker-$(date '+%Y%m%d').csv"

cat > "$OUTPUT_FILE" << 'CSV_EOF'
Phase,TaskID,TaskName,Description,CMMCDomain,SourceRef,DependsOn,Assignee,Status,StartDate,CompletedDate,TestedBy,TestDate,TestResult,EvidenceLocation,Notes
0-Planning,0.1,Define CMMC Assessment Scope,"Determine enterprise vs enclave scope per 32 CFR 170.19(c)",ALL,"[4] 'entire enterprise network or for a specific enclave(s)'",None,,Not Started,,,,,,,"Document in SSP"
0-Planning,0.2,Understand RSC-P Azure Capabilities,"Review key features terminology and architecture of Gen2",CM,"[3] Phase 1: Planning and preparation",None,,Not Started,,,,,,,"No Gen1 migration path [3]"
0-Planning,0.3,Plan User and Access Management,"Define RBAC roles MFA requirements access policies",AC|IA,"[3] 'plan user and access management within RSC-P for Azure'",0.2,,Not Started,,,,,,,"Mandatory MFA [3]"
0-Planning,0.4,Review Required Permissions,"Review permission categories; implement least-permission model",AC|CM,"[3] 'carefully review all necessary permissions'",0.2,,Not Started,,,,,,,"6 workloads supported [3]"
0-Planning,0.5,Understand Azure Policy Restrictions,"Review Azure policies that may affect RSC-P operations",CM,"[3] 'Azure policy restrictions that can interface with RSC-P operations'",0.4,,Not Started,,,,,,,""
0-Planning,0.6,Identify Assessment Objects,"Document specifications mechanisms activities individuals",ALL,"[4] 'Assessment objects identify the specific items being assessed'",0.1,,Not Started,,,,,,,"Interview Examine Test [4]"
1-AzureFoundation,1.1,Connect to Azure Government,"Run 01-connect-azure-gov.sh",AC|SC,"[3] Azure US Gov endpoints",0.5,,Not Started,,,,,,,"Script: 01-connect-azure-gov.sh"
1-AzureFoundation,1.2,Validate Endpoint Connectivity,"Run 02-validate-endpoints.sh — test all 9 endpoints",SC,"[3] Azure US Gov URL table",1.1,,Not Started,,,,,,,"Script: 02-validate-endpoints.sh"
1-AzureFoundation,1.3,Create Service Principal,"Run 03-create-service-principal.sh",IA|AC,"[3] OAuth or manual setup",1.1,,Not Started,,,,,,,"Script: 03-create-service-principal.sh"
1-AzureFoundation,1.4,Create Storage Account,"Run 04-create-storage-account.sh — Standard V2 required",MP|SC,"[3] 'Creating a storage account with a storage container'",1.1,,Not Started,,,,,,,"Script: 04-create-storage-account.sh"
1-AzureFoundation,1.5,Create Key Vault,"Run 05-create-key-vault.sh — RSA key for archival encryption",MP|SC,"[3] 'generating an RSA key or using keys in Azure Key Vault'",1.1,,Not Started,,,,,,,"Script: 05-create-key-vault.sh"
1-AzureFoundation,1.6,Allowlist Key Vault Endpoint,"Add vault-name.vault.azure.net to CDM/cluster firewall",SC,"[3] 'allowlist the vault-name.vault.azure.net endpoint'",1.5,,Not Started,,,,,,,"Required for Key Vault encryption [3]"
2-CloudAccount,2.1,Add Azure Subscription to RSC-P,"Configure chosen auth method (OAuth or manual) in RSC-P console",CM|AC,"[3] 'adding the Azure subscription to RSC-P'",1.3,,Not Started,,,,,,,"RSC-P Console"
2-CloudAccount,2.2,Grant Archiving Permissions,"Assign permissions required for archiving to RSC-P SP",AC|CM,"[3] 'Granting Azure permissions required for archiving'",2.1,,Not Started,,,,,,,"Least-permission model [3]"
2-CloudAccount,2.3,Run Permission Validation,"Run 08-run-permission-validation.sh — all 6 workloads",CM|AC,"[3] Permission validation for 6 Azure features",2.2,,Not Started,,,,,,,"Script: 08-run-permission-validation.sh"
2-CloudAccount,2.4,Remediate Missing Permissions,"Fix gaps reported by RSC-P at sub and RG level",CM|AC,"[3] 'RSC-P reports the missing permissions grouped by assignment level'",2.3,,Not Started,,,,,,,"Re-run validation after"
3-Infrastructure,3.1,Set Up Exocompute,"Configure Exocompute for indexing and file recovery",CM,"[3] 'configuring Exocompute on Azure'",2.4,,Not Started,,,,,,,"RSC-P Console — Phase 3.a [3]"
3-Infrastructure,3.2,Set Up Azure Storage Tiering,"Configure archival locations for long-term storage",MP|CM,"[3] 'configure Azure Storage Tiering to manage archival locations'",3.1|1.4,,Not Started,,,,,,,"RSC-P Console — Phase 3.b [3]"
3-Infrastructure,3.3,Configure Encryption,"Configure RSA key or Key Vault encryption for archival",MP|SC,"[3] 'Configuring data encryption to secure data at rest'",1.5|3.2,,Not Started,,,,,,,"AES-256 at rest [3]"
3-Infrastructure,3.4,Create Archival Location,"Create archival location in RSC-P for Rubrik cluster",MP,"[3] 'Creating an archival location for the Rubrik cluster'",3.3,,Not Started,,,,,,,"RSC-P Console"
3-Infrastructure,3.5,Configure SLA Domain,"Create SLA Domain with archival policy targeting location",MP|IR,"[3] 'Configuring an SLA Domain with an archival policy'",3.4,,Not Started,,,,,,,"Global policy model [3]"
3-Infrastructure,3.6,Verify No External Lifecycle Policies,"Confirm no Azure lifecycle policies on archival storage",CM,"[3] 'Do not use lifecycle policies outside of RSC-P...causes restore failures'",3.4,,Not Started,,,,,,,"CRITICAL WARNING [3]"
4-Authentication,4.1,Configure SSO,"Run 06-configure-sso.sh — SAML 2.0 via Azure",IA|AC,"[3] 'SAML 2.0 protocol'",1.1,,Not Started,,,,,,,"Script: 06-configure-sso.sh"
4-Authentication,4.2,Configure IP Allowlist,"Run 07-configure-ip-allowlist.sh",AC|SC,"[3] 'restrict login access to IPv4 addresses ranges or subnets'",4.1,,Not Started,,,,,,,"Script: 07-configure-ip-allowlist.sh"
4-Authentication,4.3,Verify MFA Enforcement,"Confirm mandatory MFA active for all users",IA,"[3] 'strong passwords and mandatory MFA'",4.1,,Not Started,,,,,,,"MFA is MANDATORY [3]"
5-DataProtection,5.1,Assign SLA to Azure VMs,"Apply SLA Domain to VM workloads",MP|IR,"[3] 'automate backup recovery and replication'",3.5,,Not Started,,,,,,,"Supported workload [3]"
5-DataProtection,5.2,Assign SLA to Blob Storage,"Apply SLA Domain to Blob workloads",MP,"[3] Permission validation confirms Blob support",3.5,,Not Started,,,,,,,"Supported workload [3]"
5-DataProtection,5.3,Assign SLA to SQL Database,"Apply SLA Domain to SQL DB workloads",MP,"[3] Permission validation confirms SQL DB support",3.5,,Not Started,,,,,,,"Supported workload [3]"
5-DataProtection,5.4,Assign SLA to SQL MI,"Apply SLA Domain to SQL MI workloads",MP,"[3] Permission validation confirms SQL MI support",3.5,,Not Started,,,,,,,"Supported workload [3]"
5-DataProtection,5.5,Validate First Backups,"Confirm successful backup for each workload type",MP|IR,"[3] 'protected against accidental deletions ransomware'",5.1|5.2|5.3|5.4,,Not Started,,,,,,,"Critical milestone"
5-DataProtection,5.6,Test Recovery,"Execute test recovery for each workload type",IR|MP,"[3] 'automate backup recovery and replication'",5.5,,Not Started,,,,,,,"Document for C3PAO [4]"
6-Evidence,6.1,Document SSP,"Add RSC-P Gen2 to System Security Plan",CA,"[4] SSP referenced in assessment objects",5.6,,Not Started,,,,,,,"Metadata-only AES-256 TLS v1.2 MFA RBAC [3]"
6-Evidence,6.2,Create POA&M,"Identify deficiencies plan corrections implement",CA,"[4] 'Develop and implement plans of action'",5.6,,Not Started,,,,,,,"[a] identify [b] plan [c] implement [4]"
6-Evidence,6.3,Collect All Domain Evidence,"Gather evidence for AC AU CM IA IR MP SC SI domains",ALL,"[4] 'review information and evidence to verify'",5.6,,Not Started,,,,,,,"Support Interview Examine Test [4]"
6-Evidence,6.4,Prepare for Interviews,"Train admins on RSC-P operations and CMMC responses",ALL,"[4] Assessment includes Interview method",6.3,,Not Started,,,,,,,"Personnel with security responsibilities [4]"
6-Evidence,6.5,Conduct Self-Assessment,"Internal pre-assessment before C3PAO engagement",ALL,"[4] 'self-assessment...to evaluate its own CMMC Level'",6.4,,Not Started,,,,,,,""
CSV_EOF

TOTAL=$(tail -n +2 "$OUTPUT_FILE" | wc -l | tr -d ' ')

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  ✅ Task Tracker Generated"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Output: $OUTPUT_FILE"
echo "  Total Tasks: $TOTAL"
echo ""
echo "  Phase Breakdown:"
tail -n +2 "$OUTPUT_FILE" | cut -d',' -f1 | sort | uniq -c | sort -k2
echo ""
echo "  Open in Numbers/Excel: open \"$OUTPUT_FILE\""
echo ""