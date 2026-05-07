#!/bin/bash

#
# Script 08: RSC-P Permission Validation Guide
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Guides through RSC-P permission validation for all supported workloads
# Source: RSC-P User Guide [3] — "RSC-P supports permission validation for the 
#         following Azure features..."
# CMMC Reference: CM (Configuration Management), AC (Access Control)
#
# Usage: chmod +x 08-run-permission-validation.sh && ./08-run-permission-validation.sh
#

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Permission Validation"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  CMMC Domains: CM.L2-3.4.x, AC.L2-3.1.x"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  SUPPORTED WORKLOADS FOR VALIDATION [3]:"
echo ""
echo "    1. Virtual Machine and Managed Disk protection"
echo "    2. Exocompute on Azure"
echo "    3. Azure Blob storage"
echo "    4. Azure SQL Database protection"
echo "    5. Azure SQL Managed Instance protection"
echo "    6. Cloud native archival"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  SECURITY ASSURANCES [3]:"
echo ""
echo "    ✓ 'Scripts are strictly read-only' [3]"
echo "    ✓ 'Do not create, update, or delete any data' [3]"
echo "    ✓ 'RSC-P never receives your Azure credentials"
echo "       directly because you run the scripts locally"
echo "       within your Azure session' [3]"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  VALIDATION METHODS [3]:"
echo ""
echo "    • OAuth (automated)"
echo "    • Without OAuth (manual) — Bash or PowerShell"
echo ""
echo "    'You can use either of the methods regardless of how"
echo "     you configured your Azure subscriptions.' [3]"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  MANUAL (NON-OAUTH) PROCEDURE [3]:"
echo ""
echo "    a. In RSC-P: Navigate to permission validation wizard"
echo "    b. Select script type: Bash or PowerShell [3]"
echo "    c. Copy the script"
echo "    d. Open Azure Cloud Shell, paste and run"
echo "    e. Script returns permissions in JSON format [3]"
echo "    f. Copy JSON output"
echo "    g. Paste into 'Paste Script Output here' field in RSC-P [3]"
echo "    h. Click Next"
echo "    i. RSC-P generates report of missing permissions [3]"
echo ""
echo "  REPORT OUTPUT [3]:"
echo "    'RSC-P reports the missing permissions grouped by"
echo "     assignment level, that is, subscription level and"
echo "     resource group level.' [3]"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Create tracking sheet

set -euo pipefail
mkdir -p ./evidence
chmod 700 ./evidence
OUTPUT="./evidence/permission-validation-tracker-$(date '+%Y%m%d').csv"

cat > "$OUTPUT" << 'EOF'
Workload,ValidationMethod,DateValidated,Result,MissingPermissions_Sub,MissingPermissions_RG,RemediatedDate,RevalidatedDate,FinalResult,EvidenceFile,Source
Virtual Machine and Managed Disk protection,,,,,,,,,"","[3]"
Exocompute on Azure,,,,,,,,,"","[3]"
Azure Blob storage,,,,,,,,,"","[3]"
Azure SQL Database protection,,,,,,,,,"","[3]"
Azure SQL Managed Instance protection,,,,,,,,,"","[3]"
Cloud native archival,,,,,,,,,"","[3]"
EOF

echo "  ✅ Validation tracker exported: $OUTPUT"
echo ""
echo "  PROCESS:"
echo "    1. Run validation for each of the 6 workloads above"
echo "    2. Record results in the tracker CSV"
echo "    3. If missing permissions found:"
echo "       a. Remediate (add minimum required permissions)"
echo "       b. Re-run validation"
echo "       c. Record final PASS result"
echo "    4. Save validation reports as CMMC evidence (CM domain)"
echo ""
echo "  For C3PAO assessment [4]:"
echo "    • Assessors will EXAMINE permission validation reports"
echo "    • Assessors will INTERVIEW admin about permission design"
echo "    • Assessors will TEST by reviewing actual SP permissions"
echo ""