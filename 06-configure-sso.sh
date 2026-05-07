#!/bin/bash

#
# Script 06: SSO Configuration Guide for RSC-P
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Guides through Azure SSO setup for RSC-P via SAML 2.0
# Source: RSC-P User Guide [3] — "through the Azure portal using the SAML 2.0 protocol"
# CMMC Reference: IA (Identification & Authentication), AC (Access Control)
#
# NOTE: This is a guided configuration script — SSO requires manual steps in both
#       Azure Portal and RSC-P Console that cannot be fully automated.
#
# Usage: chmod +x 06-configure-sso.sh && ./06-configure-sso.sh
#

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — SSO Configuration (SAML 2.0)"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  Protocol: SAML 2.0 [3]"
echo "  CMMC Domains: IA.L2-3.5.x, AC.L2-3.1.x"
echo ""
echo "  'Rubrik Security Cloud - Private authentication restricts"
echo "   access to a specified set of users through strong"
echo "   passwords and mandatory MFA.' [3]"
echo ""
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  STEP 1: Retrieve SAML Info from RSC-P [3]"
echo "  ─────────────────────────────────────────"
echo "  → Log in to RSC-P as Administrator"
echo "  → Open app tray > Settings"
echo "  → Click Security > SSO"
echo "  → Note the Entity ID and Callback URL"
echo ""
read -p "  Press Enter when Step 1 is complete..."
echo ""
echo "  STEP 2: Create Non-Gallery Enterprise App in Azure [3]"
echo "  ─────────────────────────────────────────────────────"
echo "  → Azure Portal > Enterprise Applications"
echo "  → New Application > Create your own application"
echo "  → Name: 'Rubrik RSC-P Gen2'"
echo "  → Select: 'Integrate any other application...'"
echo "  → Create"
echo ""
read -p "  Press Enter when Step 2 is complete..."
echo ""
echo "  STEP 3: Download Azure SAML Metadata [3]"
echo "  ──────────────────────────────────────────"
echo "  → Enterprise App > Single sign-on > SAML"
echo "  → Section 3: SAML Signing Certificate"
echo "  → Download 'Federation Metadata XML'"
echo ""
read -p "  Press Enter when you have the Azure metadata file..."
echo ""
echo "  STEP 4: Upload Azure Metadata to RSC-P [3]"
echo "  ────────────────────────────────────────────"
echo "  → RSC-P > Settings > Security > SSO"
echo "  → 'In the Provide Identity Provider information to Rubrik"
echo "     section, drag and drop the metadata file.' [3]"
echo ""
echo "  → RSC-P auto-fills: [3]"
echo "    • Identity Provider Entity ID"
echo "    • Single Sign-on URL"
echo "    • Identity Provider Signing Certificate"
echo ""
echo "  → RSC-P enables the Download button for Rubrik metadata [3]"
echo ""
read -p "  Press Enter when Step 4 is complete..."
echo ""
echo "  STEP 5: Download Rubrik Metadata & Upload to Azure [3]"
echo "  ───────────────────────────────────────────────────────"
echo "  → Download Rubrik metadata from RSC-P"
echo "  → 'Azure requires you to upload the Rubrik metadata file"
echo "     to the enterprise application.' [3]"
echo "  → Upload in Azure: Enterprise App > Single sign-on >"
echo "     Upload metadata file"
echo ""
read -p "  Press Enter when Step 5 is complete..."
echo ""
echo "  STEP 6: Configure Attributes, Claims, Name ID [3]"
echo "  ──────────────────────────────────────────────────"
echo ""
echo "  ⚠️  CRITICAL: 'You must ensure to use your email address"
echo "     to configure the name ID in Azure portal.' [3]"
echo ""
echo "  → Enterprise App > Single sign-on > Attributes & Claims"
echo "  → Edit Name Identifier: user.mail (or user.userprincipalname"
echo "    if UPN = email)"
echo ""
read -p "  Press Enter when Step 6 is complete..."
echo ""
echo "  STEP 7: Create Custom App Roles [3]"
echo "  ─────────────────────────────────────"
echo "  → 'Azure requires you to create custom app roles to"
echo "     determine the permissions for user accounts that log"
echo "     in to RSC-P using Azure SSO.' [3]"
echo ""
echo "  → App Registration > App Roles > Create app role"
echo "  → Create roles matching your RSC-P RBAC structure"
echo "    (e.g., RSC-P-Admin, RSC-P-BackupAdmin, RSC-P-ReadOnly)"
echo ""
read -p "  Press Enter when Step 7 is complete..."
echo ""
echo "  STEP 8: Assign Roles to Users [3]"
echo "  ────────────────────────────────────"
echo "  → 'Azure requires you to assign the custom app roles to"
echo "     user accounts who need SSO access to RSC-P.' [3]"
echo ""
echo "  → Enterprise App > Users and groups > Add user/group"
echo "  → Assign appropriate role to each user"
echo ""
read -p "  Press Enter when Step 8 is complete..."
echo ""
echo "  STEP 9: Authorize SSO in RSC-P [3]"
echo "  ─────────────────────────────────────"
echo "  → Complete SSO authorization in RSC-P console"
echo ""
read -p "  Press Enter when Step 9 is complete..."
echo ""
echo "  STEP 10: Test Connection [3]"
echo "  ─────────────────────────────"
echo "  → Test SSO login from Azure enterprise app"
echo "  → Verify MFA is enforced (mandatory per [3])"
echo "  → Verify correct role mapping"
echo ""
read -p "  Press Enter when testing is complete..."
echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  ✅ SSO Configuration Complete"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  VERIFICATION CHECKLIST:"
echo "  □ SSO login works for assigned users"
echo "  □ MFA enforced (mandatory [3])"
echo "  □ RBAC roles map correctly"
echo "  □ Name ID uses email address [3]"
echo "  □ Non-assigned users are blocked"
echo ""

# Create evidence checklist

set -euo pipefail
mkdir -p ./evidence
chmod 700 ./evidence
cat > "./evidence/sso-config-checklist-$(date '+%Y%m%d').csv" << 'EOF'
Step,Description,SourceRef,Status,CompletedDate,CompletedBy,Notes
1,Retrieved SAML info from RSC-P,"[3]",,,, 
2,Created non-gallery enterprise app,"[3]",,,,
3,Downloaded Azure SAML metadata,"[3]",,,,
4,Uploaded Azure metadata to RSC-P — auto-filled Entity ID and SSO URL and cert,"[3]",,,,
5,Downloaded Rubrik metadata and uploaded to Azure,"[3]",,,,
6,Configured attributes claims and Name ID (MUST be email),"[3] 'You must ensure to use your email address'",,,,"CRITICAL"
7,Created custom app roles for RSC-P permissions,"[3]",,,,
8,Assigned roles to users,"[3]",,,,
9,Authorized SSO in RSC-P,"[3]",,,,
10,Tested connection and verified MFA,"[3] 'mandatory MFA'",,,,
EOF

echo "  Evidence checklist exported:"
echo "    ./evidence/sso-config-checklist-$(date '+%Y%m%d').csv"
echo ""