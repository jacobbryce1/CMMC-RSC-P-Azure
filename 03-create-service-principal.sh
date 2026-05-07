#!/bin/bash
#
# Script 03: Create Service Principal for RSC-P
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates Azure AD Service Principal for RSC-P integration
# Source: RSC-P User Guide [3] — "configuring the chosen authentication method, 
#         such as OAuth or manual setup"
# CMMC Reference: IA (Identification & Authentication), AC (Access Control)
#
# Usage: chmod +x 03-create-service-principal.sh && ./03-create-service-principal.sh
#

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Create Service Principal"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  CMMC Domains: IA.L2-3.5.x, AC.L2-3.1.x"
echo ""
echo "  'RSC-P never receives your Azure credentials directly"
echo "   because you run the scripts locally within your Azure"
echo "   session.' [3]"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Prompt for subscription ID
read -p "  Enter Subscription ID: " SUBSCRIPTION_ID
read -p "  Enter SP Display Name [sp-rubrik-rscp-gen2]: " SP_NAME
SP_NAME=${SP_NAME:-sp-rubrik-rscp-gen2}

# Validate inputs
if [[ ! "$SUBSCRIPTION_ID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
    echo "❌ Invalid Subscription ID format. Expected UUID (xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx)."
    exit 1
fi
if [[ ! "$SP_NAME" =~ ^[a-zA-Z0-9[:space:]_-]{1,120}$ ]]; then
    echo "❌ Invalid SP name. Use only alphanumeric characters, spaces, hyphens, or underscores (max 120 chars)."
    exit 1
fi

echo ""

pwsh -Command "
\$ErrorActionPreference = 'Stop'

# Set context
Write-Host 'Setting subscription context...' -ForegroundColor Yellow
Set-AzContext -SubscriptionId '$SUBSCRIPTION_ID' | Out-Null

# Create Service Principal
Write-Host 'Creating Service Principal: $SP_NAME' -ForegroundColor Yellow
\$sp = New-AzADServicePrincipal \`
    -DisplayName '$SP_NAME' \`
    -Description 'RSC-P Gen2 Service Principal for Azure Gov workload protection. CMMC L2 boundary.'

Write-Host ''
Write-Host '✅ Service Principal Created' -ForegroundColor Green
Write-Host ''
Write-Host \"  Display Name: \$(\$sp.DisplayName)\"
Write-Host \"  App ID:       \$(\$sp.AppId)\"
Write-Host \"  Object ID:    \$(\$sp.Id)\"
Write-Host ''
Write-Host '─────────────────────────────────────────────────────────'
Write-Host ''
Write-Host 'NEXT STEPS (per RSC-P User Guide [3]):' -ForegroundColor Yellow
Write-Host '  1. Use this App ID when adding Azure cloud account in RSC-P'
Write-Host '  2. Choose OAuth or manual (non-OAuth) method [3]'
Write-Host '  3. Run permission validation after assignment [3]'
Write-Host ''
Write-Host 'SECURITY:' -ForegroundColor Magenta
Write-Host '  • Store credentials securely (Key Vault recommended)'
Write-Host '  • Rotate per organizational policy'
Write-Host '  • IA.L2-3.5.x: Manage authenticators [4]'
Write-Host ''

# Export evidence
\$evidence = [PSCustomObject]@{
    DisplayName    = \$sp.DisplayName
    AppId          = \$sp.AppId
    ObjectId       = \$sp.Id
    SubscriptionId = '$SUBSCRIPTION_ID'
    CreatedDate    = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    Purpose        = 'RSC-P Gen2 Azure Gov Integration'
    Framework      = 'CMMC Level 2'
}

New-Item -ItemType Directory -Path './evidence' -Force | Out-Null
\$evidence | Export-Csv -Path './evidence/sp-creation-record-$(date '+%Y%m%d').csv' -NoTypeInformation
Write-Host '✅ Evidence exported: ./evidence/sp-creation-record-$(date '+%Y%m%d').csv' -ForegroundColor Cyan
"