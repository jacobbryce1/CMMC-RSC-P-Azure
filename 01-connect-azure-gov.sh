#!/bin/bash
#
# Script 01: Connect to Azure Government
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Establishes connection to Azure Government tenant and verifies environment
# Source: RSC-P User Guide [3] — Azure US Gov endpoints confirmed
# CMMC Reference: AC (Access Control), IA (Identification & Authentication)
#
# Usage: chmod +x 01-connect-azure-gov.sh && ./01-connect-azure-gov.sh
#

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Connect to Azure Government"
echo "═══════════════════════════════════════════════════════════"
echo ""

read -p "  Enter Azure Government Tenant (e.g. yourtenant.onmicrosoft.us): " TENANT
if [[ ! "$TENANT" =~ ^[a-zA-Z0-9.-]+\.onmicrosoft\.(us|com)$ ]]; then
    echo "❌ Invalid tenant format. Expected: yourtenant.onmicrosoft.us"
    exit 1
fi

echo ""
echo "  Tenant: $TENANT"
echo "  Environment: AzureUSGovernment"
echo ""
echo "  This script launches PowerShell Core and connects to"
echo "  Azure Government. Requires pwsh and Az module installed."
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Check if PowerShell Core is installed
if ! command -v pwsh &> /dev/null; then
    echo "❌ PowerShell Core (pwsh) not found."
    echo ""
    echo "Install with Homebrew:"
    echo "  brew install powershell/tap/powershell"
    echo ""
    exit 1
fi

# Run PowerShell commands
pwsh -Command "
Write-Host 'Connecting to Azure Government...' -ForegroundColor Yellow
Write-Host ''

# Connect to Azure Government
Connect-AzAccount -Environment AzureUSGovernment -Tenant '$TENANT'

# Verify connection
\$context = Get-AzContext
if (\$null -eq \$context) {
    Write-Host '❌ Connection failed.' -ForegroundColor Red
    exit 1
}

Write-Host '' 
Write-Host '✅ Connected successfully.' -ForegroundColor Green
Write-Host ''
Write-Host \"  Environment:  \$(\$context.Environment.Name)\"
Write-Host \"  Tenant:       \$(\$context.Tenant.Id)\"
Write-Host \"  Subscription: \$(\$context.Subscription.Name)\"
Write-Host \"  Account:      \$(\$context.Account.Id)\"
Write-Host ''

if (\$context.Environment.Name -ne 'AzureUSGovernment') {
    Write-Host '⚠️  WARNING: NOT connected to Azure Government!' -ForegroundColor Red
    Write-Host '  Ensure you are in the correct environment before proceeding.'
    exit 1
}

Write-Host '  Ready for CMMC L2 deployment.' -ForegroundColor Cyan
"