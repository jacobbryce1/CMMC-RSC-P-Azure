#!/bin/bash

#
# Script 11: Generate Configuration Validation Checklist
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates pass/fail checklist for each RSC-P security control
# Sources: [3] RSC-P User Guide, [4] CMMC Assessment Guide Level 2
#
# Usage: chmod +x 11-generate-validation-checklist.sh && ./11-generate-validation-checklist.sh
#

set -euo pipefail

OUTPUT_FILE="./CMMC-L2-Validation-Checklist-$(date '+%Y%m%d').csv"

cat > "$OUTPUT_FILE" << 'CSV_EOF'
Category,CheckID,ValidationItem,ExpectedResult,SourceRef,CMMCDomain,ValidatedBy,ValidationDate,ActualResult,Pass_Fail,RemediationNeeded,RemediationDate,Notes
Encryption-Transit,ENC-01,TLS v1.2 only for cluster communication,All connections use TLS v1.2,"[3] 'exclusively over HTTPS using TLS v1.2 only'",SC,,,,,,,
Encryption-Transit,ENC-02,Strong ciphers with forward secrecy,Cipher suites include ECDHE or DHE,"[3] 'requires strong ciphers with forward secrecy for all connections'",SC,,,,,,,
Encryption-Transit,ENC-03,HTTPS-only access,HTTP connections rejected,"[3] 'accesses data on Rubrik clusters exclusively over HTTPS'",SC,,,,,,,
Encryption-Rest,ENC-04,AES-256 at rest,Data encrypted with AES-256 256-bit keys,"[3] 'AES-256 encryption using a symmetric key algorithm and keys sized at 256 bits'",MP,,,,,,,
Encryption-Rest,ENC-05,Pre-write encryption,Data encrypted before written to disk,"[3] 'Data is encrypted before being written to disk'",MP,,,,,,,
Encryption-Rest,ENC-06,Key Vault integration,Archival uses RSA key or Azure Key Vault,"[3] 'generating an RSA key or using keys in Azure Key Vault for encryption'",MP|SC,,,,,,,
Encryption-Rest,ENC-07,Key Vault endpoint allowlisted,vault.azure.net allowlisted on clusters,"[3] 'allowlist the vault-name.vault.azure.net endpoint'",SC,,,,,,,
Authentication,AUTH-01,Mandatory MFA enforced,All users get MFA prompt,"[3] 'strong passwords and mandatory MFA'",IA,,,,,,,
Authentication,AUTH-02,Strong password policy,Passwords meet complexity requirements,"[3] 'strong passwords'",IA,,,,,,,
Authentication,AUTH-03,SSO via SAML 2.0,SSO configured with Azure enterprise app,"[3] 'through the Azure portal using the SAML 2.0 protocol'",IA,,,,,,,
Authentication,AUTH-04,Name ID uses email,SAML Name ID = email address,"[3] 'You must ensure to use your email address to configure the name ID'",IA,,,,,,,"CRITICAL"
Authentication,AUTH-05,Azure metadata uploaded to RSC-P,Entity ID and SSO URL auto-populated,"[3] 'RSC-P fills the Identity Provider Entity ID Single Sign-on URL and Signing Certificate'",IA,,,,,,,
Authentication,AUTH-06,Rubrik metadata uploaded to Azure,Rubrik metadata in enterprise app,"[3] 'Azure requires you to upload the Rubrik metadata file'",IA,,,,,,,
Authentication,AUTH-07,Custom app roles created,Roles exist for RSC-P permissions,"[3] 'create custom app roles to determine the permissions'",AC|IA,,,,,,,
Authentication,AUTH-08,Roles assigned to users,All SSO users have role assignment,"[3] 'assign the custom app roles to user accounts'",AC,,,,,,,
Authentication,AUTH-09,Strong access key for clusters,Clusters authenticate with strong key,"[3] 'uses a strong access key for authentication of Rubrik clusters'",IA,,,,,,,
AccessControl,AC-01,RBAC restricts by role,Users see only their authorized resources,"[3] 'access rights are restricted to the relevant associated information and resources'",AC,,,,,,,
AccessControl,AC-02,IP allowlist configured,Login restricted to specified IPs,"[3] 'restrict login access to a specified list of IPv4 addresses'",AC|SC,,,,,,,
AccessControl,AC-03,Allowlist blocks unauthorized logins,Login from non-listed IP rejected,"[3] 'block unauthorized login attempts'",AC|SC,,,,,,,
AccessControl,AC-04,Allowlist blocks unauth API calls,API call from non-listed IP rejected,"[3] 'block...unauthenticated API calls'",AC|SC,,,,,,,
AccessControl,AC-05,Custom roles with distinct permissions,Multiple roles with different boundaries,"[3] 'Create a role by using a custom template or a predefined template'",AC,,,,,,,
AccessControl,AC-06,Least-permission model,Basic permission category selected,"[3] 'implement the least-permission model for enhanced security'",AC|CM,,,,,,,
DataSecurity,DS-01,Metadata-only access,RSC-P does not access actual data,"[3] 'RSC-P does not access the data on Rubrik clusters'",MP,,,,,,,
DataSecurity,DS-02,Data isolation,Logically partitioned databases,"[3] 'isolating individual customer data into logically partitioned databases'",SC,,,,,,,
DataSecurity,DS-03,Data residency,Instance based on geographic location,"[3] 'ensures data residency by enabling instances based on geographical location'",MP,,,,,,,
WebSecurity,WEB-01,Session hijacking protection,Protected against session hijacking,"[3] 'protects from session hijacking'",SC,,,,,,,
WebSecurity,WEB-02,Script insertion protection,Protected against XSS,"[3] 'script insertion'",SC,,,,,,,
WebSecurity,WEB-03,CSRF protection,Protected against CSRF,"[3] 'cross-site request forgery'",SC,,,,,,,
Azure-Endpoints,AZ-01,login.microsoftonline.us reachable,TCP 443 PASS,"[3] Azure US Gov URL table",SC,,,,,,,
Azure-Endpoints,AZ-02,graph.microsoft.us reachable,TCP 443 PASS,"[3] Azure US Gov URL table",SC,,,,,,,
Azure-Endpoints,AZ-03,management.usgovcloudapi.net reachable,TCP 443 PASS,"[3] Azure US Gov URL table",SC,,,,,,,
Azure-Endpoints,AZ-04,*.cx.aks.containerservice.azure.us reachable,TCP 443 PASS,"[3] Azure US Gov URL table",SC,,,,,,,
Azure-Endpoints,AZ-05,mcr.microsoft.com reachable,TCP 443 PASS,"[3] Azure US Gov URL table",SC,,,,,,,
Archival,ARCH-01,Storage account Standard V2,Not Premium,"[3] 'Standard general-purpose V2...Premium not supported'",CM,,,,,,,
Archival,ARCH-02,No anonymous container access,Anonymous access disabled,"[3] 'does not allow anonymous access'",AC,,,,,,,
Archival,ARCH-03,Encryption configured,RSA or Key Vault encryption active,"[3] 'Configuring data encryption to secure data at rest'",MP|SC,,,,,,,
Archival,ARCH-04,SLA Domain with archival policy,SLA targets archival location,"[3] 'Configuring an SLA Domain with an archival policy'",MP,,,,,,,
Archival,ARCH-05,No external lifecycle policies,No Azure policies moving to offline tier,"[3] 'Do not use lifecycle policies outside of RSC-P'",CM,,,,,,,"Causes restore failures [3]"
Validation,VAL-01,Permission validation — VM/Disk,No missing permissions,"[3] 'Virtual Machine and Managed Disk protection'",CM|AC,,,,,,,
Validation,VAL-02,Permission validation — Exocompute,No missing permissions,"[3] 'Exocompute on Azure'",CM|AC,,,,,,,
Validation,VAL-03,Permission validation — Blob,No missing permissions,"[3] 'Azure Blob storage'",CM|AC,,,,,,,
Validation,VAL-04,Permission validation — SQL DB,No missing permissions,"[3] 'Azure SQL Database protection'",CM|AC,,,,,,,
Validation,VAL-05,Permission validation — SQL MI,No missing permissions,"[3] 'Azure SQL Managed Instance protection'",CM|AC,,,,,,,
Validation,VAL-06,Permission validation — Archival,No missing permissions,"[3] 'Cloud native archival'",CM|AC,,,,,,,
Platform,PLAT-01,RSC-P Gen2 v3.6.4 deployed,Correct version running,"[3] 'Gen2 Version 3.6.4'",CM,,,,,,,
Platform,PLAT-02,On-premises installation,Not SaaS,"[3] 'on-premises installation'",SC|PE,,,,,,,
Platform,PLAT-03,Hardware appliance platform,Scale-out architecture,"[3] 'hardware appliance-based platform with a scale-out architecture'",PE,,,,,,,
Platform,PLAT-04,No Gen1 migration,Fresh Gen2 deployment,"[3] 'migrating from Gen1...is not supported'",CM,,,,,,,
DataProtection,DP-01,SLA Domains assigned to workloads,All CUI workloads protected,"[3] 'global policy model called an SLA Domain'",MP|IR,,,,,,,
DataProtection,DP-02,Backups completing successfully,No failures in backup jobs,RSC-P console verification,MP,,,,,,,
DataProtection,DP-03,Recovery tested and documented,At least one successful test,"[3] recovery capability; [4] Test method",IR|MP,,,,,,,
CSV_EOF

TOTAL=$(tail -n +2 "$OUTPUT_FILE" | wc -l | tr -d ' ')

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  ✅ Validation Checklist Generated"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Output: $OUTPUT_FILE"
echo "  Total Checks: $TOTAL"
echo ""
echo "  Category Breakdown:"
tail -n +2 "$OUTPUT_FILE" | cut -d',' -f1 | sort | uniq -c | sort -rn
echo ""
echo "  Instructions:"
echo "    1. Open in Numbers/Excel"
echo "    2. For each item: perform validation"
echo "    3. Fill: ValidatedBy, ValidationDate, ActualResult, Pass_Fail"
echo "    4. If FAIL: document RemediationNeeded and target date"
echo "    5. Re-validate after remediation"
echo ""
echo "  Open: open \"$OUTPUT_FILE\""
echo ""