#!/bin/bash
#
# Script 04: Create Storage Account for RSC-P Archival
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates Azure storage account with container for RSC-P archival
# Source: RSC-P User Guide [3] — "Creating a storage account with a storage 
#         container in Azure" (archival prerequisite)
# CMMC Reference: MP (Media Protection), SC (System & Communications Protection)
#
# Usage: chmod +x 04-create-storage-account.sh && ./04-create-storage-account.sh
#

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Create Archival Storage Account"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  'Archiving data center workloads from a Rubrik cluster"
echo "   to Microsoft Azure requires specific configuration on"
echo "   Azure and RSC-P before archiving can begin.' [3]"
echo ""
echo "  CMMC Domains: MP.L2-3.8.x, SC.L2-3.13.x"
echo ""
echo "  IMPORTANT [3]: 'Rubrik CDM supports archiving only to"
echo "  the Standard general-purpose V2 Azure storage account"
echo "  type. Premium storage accounts are not supported.'"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

read -p "  Enter Subscription ID: " SUBSCRIPTION_ID
read -p "  Enter Resource Group Name: " RG_NAME
read -p "  Enter Storage Account Name (lowercase, 3-24 chars): " STORAGE_NAME
read -p "  Enter Location [usgovvirginia]: " LOCATION
LOCATION=${LOCATION:-usgovvirginia}
read -p "  Enter Container Name [rubrik-archival]: " CONTAINER_NAME
CONTAINER_NAME=${CONTAINER_NAME:-rubrik-archival}

# Validate inputs
if [[ ! "$SUBSCRIPTION_ID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
    echo "❌ Invalid Subscription ID format. Expected UUID."
    exit 1
fi
if [[ ! "$RG_NAME" =~ ^[a-zA-Z0-9._-]{1,90}$ ]]; then
    echo "❌ Invalid Resource Group name. Use alphanumeric, periods, underscores, or hyphens (max 90 chars)."
    exit 1
fi
if [[ ! "$STORAGE_NAME" =~ ^[a-z0-9]{3,24}$ ]]; then
    echo "❌ Invalid Storage Account name. Must be 3-24 lowercase alphanumeric characters only."
    exit 1
fi
if [[ ! "$CONTAINER_NAME" =~ ^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$ ]]; then
    echo "❌ Invalid Container name. Must be 3-63 lowercase alphanumeric or hyphens, start/end with alphanumeric."
    exit 1
fi

echo ""

pwsh -Command "
\$ErrorActionPreference = 'Stop'

Set-AzContext -SubscriptionId '$SUBSCRIPTION_ID' | Out-Null

# Create Resource Group
Write-Host 'Step 1: Creating Resource Group...' -ForegroundColor Yellow
New-AzResourceGroup \`
    -Name '$RG_NAME' \`
    -Location '$LOCATION' \`
    -Tag @{
        'Purpose'            = 'RSC-P-Archival'
        'Framework'          = 'CMMC-L2'
        'DataClassification' = 'CUI'
        'ManagedBy'          = 'RSC-P-Gen2'
    } -Force | Out-Null
Write-Host '  ✅ Resource Group: $RG_NAME' -ForegroundColor Green

# Create Storage Account (Standard V2 per [3])
Write-Host 'Step 2: Creating Storage Account (Standard V2)...' -ForegroundColor Yellow
\$sa = New-AzStorageAccount \`
    -ResourceGroupName '$RG_NAME' \`
    -Name '$STORAGE_NAME' \`
    -Location '$LOCATION' \`
    -SkuName 'Standard_GRS' \`
    -Kind 'StorageV2' \`
    -MinimumTlsVersion 'TLS1_2' \`
    -AllowBlobPublicAccess \$false \`
    -EnableHttpsTrafficOnly \$true \`
    -Tag @{
        'Purpose'            = 'RSC-P-Archival'
        'Framework'          = 'CMMC-L2'
        'DataClassification' = 'CUI'
        'Encryption'         = 'Required'
    }
Write-Host '  ✅ Storage Account: $STORAGE_NAME' -ForegroundColor Green
Write-Host '     Type: Standard general-purpose V2 (required by RSC-P [3])'
Write-Host '     TLS:  1.2 minimum'
Write-Host '     Public Access: Disabled'

# Create Container (no anonymous access per [3])
Write-Host 'Step 3: Creating Storage Container...' -ForegroundColor Yellow
\$ctx = \$sa.Context
New-AzStorageContainer \`
    -Name '$CONTAINER_NAME' \`
    -Context \$ctx \`
    -Permission Off | Out-Null
Write-Host '  ✅ Container: $CONTAINER_NAME (no anonymous access)' -ForegroundColor Green

Write-Host ''
Write-Host '═══════════════════════════════════════════════════════════' -ForegroundColor Cyan
Write-Host '  Storage Account Ready for RSC-P Archival' -ForegroundColor Cyan
Write-Host '═══════════════════════════════════════════════════════════' -ForegroundColor Cyan
Write-Host ''
Write-Host 'REMAINING ARCHIVAL STEPS (per RSC-P User Guide [3]):' -ForegroundColor Yellow
Write-Host '  □ Create cloud account for data center storage in RSC-P'
Write-Host '  □ Grant Azure permissions required for archiving to RSC-P'
Write-Host '  □ Configure data encryption (RSA key or Azure Key Vault) [3]'
Write-Host '  □ Create archival location for the Rubrik cluster'
Write-Host '  □ Configure SLA Domain with archival policy [3]'
Write-Host ''
Write-Host '⚠️  WARNING [3]:' -ForegroundColor Red
Write-Host '  \"Do not use lifecycle policies outside of RSC-P to move'
Write-Host '   Azure archiving data to an offline storage tier. Using'
Write-Host '   third-party tools to move data to an offline tier causes'
Write-Host '   restore failures.\" [3]'
Write-Host ''

# Export evidence
\$config = [PSCustomObject]@{
    SubscriptionId  = '$SUBSCRIPTION_ID'
    ResourceGroup   = '$RG_NAME'
    StorageAccount  = '$STORAGE_NAME'
    Container       = '$CONTAINER_NAME'
    Location        = '$LOCATION'
    AccountKind     = 'StorageV2 (Standard general-purpose V2)'
    TLSVersion      = 'TLS1_2'
    PublicAccess     = 'Disabled'
    HTTPSOnly       = 'True'
    AnonymousAccess = 'Disabled'
    CreatedDate     = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    Source          = 'RSC-P User Guide [3]'
}
New-Item -ItemType Directory -Path './evidence' -Force | Out-Null
\$config | Export-Csv -Path './evidence/storage-config-$(date '+%Y%m%d').csv' -NoTypeInformation
Write-Host '✅ Evidence exported: ./evidence/storage-config-$(date '+%Y%m%d').csv' -ForegroundColor Cyan
"