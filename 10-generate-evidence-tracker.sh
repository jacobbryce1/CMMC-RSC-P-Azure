#!/bin/bash

#
# Script 10: Generate CMMC L2 Evidence Collection Tracker
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates CSV tracking evidence needed for each CMMC domain
# Sources: [3] RSC-P User Guide, [4] CMMC Assessment Guide Level 2
#
# Usage: chmod +x 10-generate-evidence-tracker.sh && ./10-generate-evidence-tracker.sh
#

set -euo pipefail

OUTPUT_FILE="./CMMC-L2-Evidence-Tracker-$(date '+%Y%m%d').csv"

cat > "$OUTPUT_FILE" << 'CSV_EOF'
CMMCDomain,RequirementArea,RSCPCapability,SourceRef,EvidenceToCollect,AssessMethod_Examine,AssessMethod_Test,AssessMethod_Interview,Collected,CollectedDate,Location,ReviewedBy,Notes
AC,Limit system access to authorized users,"Strong passwords and mandatory MFA","[3] 'restricts access through strong passwords and mandatory MFA'",MFA enforcement proof from RSC-P,RSC-P MFA config screenshot,Attempt login without MFA - verify blocked,Admin explains auth requirements,,,,,"Mandatory MFA [3]"
AC,Limit access by role,"RBAC restricts based on roles; access restricted to relevant resources","[3] 'access rights are restricted to the relevant associated information and resources'",Role definitions and user assignments,RSC-P role config export,Verify limited user cannot access admin functions,Admin explains role design and least privilege,,,,,"Custom or predefined templates [3]"
AC,Control remote access by IP,"IP allowlist restricts to IPv4 addresses ranges subnets","[3] 'block unauthorized login attempts and unauthenticated API calls'",IP allowlist configuration,Screenshot of IP allowlist,Attempt login from non-listed IP - verify blocked,Admin explains allowlist management,,,,,"Blocks logins AND API calls [3]"
AC,Employ least privilege,"Permission categories and least-permission model","[3] 'implement the least-permission model for enhanced security'",Permission validation report for 6 workloads,Validation report showing no excess permissions,Verify SP has minimum required permissions only,Admin explains permission scoping,,,,,""
IA,Authenticate users,"Mandatory MFA plus strong passwords","[3] 'restricts access to a specified set of users through strong passwords and mandatory MFA'",Authentication configuration and MFA proof,RSC-P auth settings screenshot,Verify MFA prompt on every login,Admin explains authentication flow,,,,,"MFA mandatory [3]"
IA,Multifactor authentication,"SSO via SAML 2.0 with mandatory MFA","[3] 'through the Azure portal using the SAML 2.0 protocol'",SSO config plus MFA policy documentation,Enterprise app SSO config in Azure,Login showing MFA challenge,Admin explains SSO and MFA architecture,,,,,"Name ID must be email [3]"
IA,Manage identifiers and authenticators,"Custom app roles; SP with strong access key","[3] 'uses a strong access key for authentication of Rubrik clusters'",Custom app role definitions and SP management docs,Role definitions in Azure,Verify authenticator rotation works,Admin explains lifecycle management,,,,,""
MP,Protect CUI at rest,"AES-256 encryption - data encrypted before disk write","[3] 'AES-256 encryption using a symmetric key algorithm and keys sized at 256 bits'",Encryption configuration and Key Vault settings,RSC-P encryption config; KV key details,Verify data encrypted at rest,Admin explains encryption architecture,,,,,"Encrypted before write [3]"
MP,Protect backups,"Automated backup via SLA Domains with archival encryption","[3] 'Configuring an SLA Domain with an archival policy'",SLA Domain config plus archival location plus recovery test,SLA Domain settings with archival policy,Execute and verify recovery from backup,Admin explains backup and recovery process,,,,,""
MP,Control access to backup media,"RSC-P works exclusively with metadata not actual data","[3] 'RSC-P does not access the data on Rubrik clusters or on objects protected'",Architecture documentation showing metadata-only pattern,Data flow diagram,Verify RSC-P operations dont expose raw CUI,Admin explains metadata-only architecture,,,,,"Metadata only [3]"
SC,Cryptographic protection in transit,"TLS v1.2 only HTTPS exclusively strong ciphers forward secrecy","[3] 'exclusively over HTTPS using TLS v1.2 only' and 'strong ciphers with forward secrecy'",TLS config evidence and cipher suite documentation,Network capture showing TLS v1.2,Verify no TLS 1.0/1.1 connections possible,Admin explains transport encryption,,,,,"TLS v1.2 ONLY [3]"
SC,Protect system boundaries,"HTTPS only plus IP allowlist blocks unauthenticated API calls","[3] 'block unauthorized login attempts and unauthenticated API calls'",Network architecture diagram plus IP allowlist,Architecture showing HTTPS-only paths,Attempt non-HTTPS connection - verify rejected,Admin explains boundary controls,,,,,""
SC,Protect against web attacks,"Protection against session hijacking script insertion CSRF","[3] 'protects from session hijacking script insertion and cross-site request forgery'",RSC-P security documentation,Security architecture reference,N/A - built into platform,Admin references RSC-P security controls,,,,,""
SI,Identify unauthorized use,"IP allowlist blocks unauthorized attempts; MFA detects compromise","[3] 'block unauthorized login attempts and unauthenticated API calls'",Blocked attempt evidence and alerting config,IP allowlist logs showing blocks,Trigger failed login from bad IP - verify detection,Admin explains detection and response,,,,,""
SI,Protect against ransomware,"Data protected against deletions ransomware and threats","[3] 'protected against accidental deletions ransomware attacks and other potential threats'",SLA Domain configs plus recovery test results,Backup and archival configuration,Demonstrate recovery proving resilience,Admin explains ransomware protection strategy,,,,,""
CM,Establish baseline configurations,"Permission validation identifies missing/incorrect permissions","[3] 'generates a report identifying any missing or incorrectly configured permissions'",Validation reports for all 6 workloads plus remediation records,Permission validation report,Run validation and review output,Admin explains baseline management,,,,,"Read-only scripts [3]"
CM,Employ least functionality,"Basic permission category; least-permission model","[3] 'implement the least-permission model'",SP permission assignments at sub and RG level,Permission scope documentation,Verify no unnecessary permissions,Admin explains permission minimization,,,,,""
AU,Create and retain audit logs,"On-premises installation - all logs within customer perimeter","[3] 'Rubrik delivers the RSC-P suite of services through an on-premises installation'",Log config showing retention and destinations,Audit log settings,Verify actions generate entries with retention,Admin explains log architecture,,,,,"All on-prem [3]"
AU,Trace actions to individuals,"Individual user auth via MFA plus RBAC","[3] 'restricts access to a specified set of users' plus RBAC",User account listing showing individual accounts,User list with unique identities,Perform action - verify log attributes to user,Admin explains accountability,,,,,""
CA,System Security Plan,"RSC-P architecture: on-prem hardware metadata-only AES-256 TLS v1.2 RBAC MFA","[3] architecture details; [4] SSP in assessment objects",SSP with RSC-P system description,SSP sections on RSC-P,N/A - documentation review,Admin walks through SSP,,,,,"Include Gen2 appliance details [3]"
CA,POA&M,"Identify deficiencies develop plan implement corrections","[4] 'Develop and implement plans of action designed to correct deficiencies'",POA&M document with status tracking,POA&M showing progress,Verify items being closed,Admin explains POA&M process,,,,,"[a] identify [b] plan [c] implement [4]"
IR,Recovery capability,"Automated backup recovery replication via SLA Domains","[3] 'automate backup recovery and replication schedules across Azure regions'",Recovery test results and SLA configs,SLA Domain plus recovery docs,Execute recovery test,Admin explains IR procedures with RSC-P,,,,,"Test annually minimum"
PE,Physical protection of RSC-P appliance,"Gen2 built on hardware appliance platform","[3] 'built from the ground up on a hardware appliance-based platform'",Physical security documentation for appliance location,Data center security docs,Verify physical access controls,Admin explains physical security,,,,,"Customer responsibility"
CSV_EOF

TOTAL=$(tail -n +2 "$OUTPUT_FILE" | wc -l | tr -d ' ')

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  ✅ Evidence Collection Tracker Generated"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Output: $OUTPUT_FILE"
echo "  Total Evidence Items: $TOTAL"
echo ""
echo "  Domain Coverage:"
tail -n +2 "$OUTPUT_FILE" | cut -d',' -f1 | sort | uniq -c | sort -rn
echo ""
echo "  Open in Numbers/Excel: open \"$OUTPUT_FILE\""
echo ""