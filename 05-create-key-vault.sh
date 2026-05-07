#!/bin/bash
#
# Script 05: Create Azure Key Vault for RSC-P Archival Encryption
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Creates Key Vault with RSA key for RSC-P data encryption
# Source: RSC-P User Guide [3] — "Configuring data encryption to secure data at 
#         rest on the Rubrik cluster by generating an RSA key or using keys in 
#         Azure Key Vault for encryption"
# CMMC Reference: MP (Media Protection), SC (System & Communications Protection)
#
# Usage: chmod +x 05-create-key-vault.sh && ./05-create-key-vault.sh
#

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Create Key Vault for Encryption"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  'Configuring data encryption to secure data at rest on"
echo "   the Rubrik cluster by generating an RSA key or using"
echo "   keys in Azure Key Vault for encryption.' [3]"
echo ""
echo "  RSC-P encrypts at rest with 'AES-256 encryption using a"
echo "  symmetric key algorithm and keys sized at 256 bits.' [3]"
echo ""
echo "  CMMC Domains: MP.L2-3.8.x, SC.L2-3.13.x"
echo ""
echo "  NOTE [3]: 'If you are using keys from Azure Key Vault"
echo "  for encryption, allowlist the vault-name.vault.azure.net"
echo "  endpoint on your CDM and cloud clusters.'"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

read -p "  Enter Subscription ID: " SUBSCRIPTION_ID
read -p "  Enter Resource Group Name: " RG_NAME
read -p "  Enter Key Vault Name (globally unique): " KV_NAME
read -p "  Enter Location [usgovvirginia]: " LOCATION
LOCATION=${LOCATION:-usgovvirginia}
read -p "  Enter Key Name [rscp-archival-encryption-key]: " KEY_NAME
KEY_NAME=${KEY_NAME:-rscp-archival-encryption-key}

# Validate inputs
if [[ ! "$SUBSCRIPTION_ID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
    echo "❌ Invalid Subscription ID format. Expected UUID."
    exit 1
fi
if [[ ! "$RG_NAME" =~ ^[a-zA-Z0-9._-]{1,90}$ ]]; then
    echo "❌ Invalid Resource Group name."
    exit 1
fi
if [[ ! "$KV_NAME" =~ ^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$ ]]; then
    echo "❌ Invalid Key Vault name. Must be 3-24 chars, start with a letter, alphanumeric and hyphens only."
    exit 1
fi
if [[ ! "$KEY_NAME" =~ ^[a-zA-Z][a-zA-Z0-9-]{0,126}$ ]]; then
    echo "❌ Invalid Key name. Must start with a letter, alphanumeric and hyphens only (max 127 chars)."
    exit 1
fi

echo ""

pwsh -Command "
\$ErrorActionPreference = 'Stop'

Set-AzContext -SubscriptionId '$SUBSCRIPTION_ID' | Out-Null

# Create Key Vault (Premium for HSM)
Write-Host 'Step 1: Creating Azure Key Vault (Premium SKU)...' -ForegroundColor Yellow
\$kv = New-AzKeyVault \`
    -Name '$KV_NAME' \`
    -ResourceGroupName '$RG_NAME' \`
    -Location '$LOCATION' \`
    -Sku 'Premium' \`
    -EnablePurgeProtection \`
    -EnableSoftDelete \`
    -SoftDeleteRetentionInDays 90 \`
    -Tag @{
        'Purpose'            = 'RSC-P-Archival-Encryption'
        'Framework'          = 'CMMC-L2'
        'DataClassification' = 'CUI'
        'CMMCDomain'         = 'MP-SC'
    }
Write-Host '  ✅ Key Vault created: $KV_NAME' -ForegroundColor Green
Write-Host '     SKU: Premium (HSM-backed)'
Write-Host '     Purge Protection: Enabled'
Write-Host '     Soft Delete: 90 days'

# Create RSA Key
Write-Host 'Step 2: Creating RSA encryption key...' -ForegroundColor Yellow
\$key = Add-AzKeyVaultKey \`
    -VaultName '$KV_NAME' \`
    -Name '$KEY_NAME' \`
    -Destination 'HSM' \`
    -KeyType 'RSA' \`
    -Size 3072
Write-Host '  ✅ RSA Key created: $KEY_NAME' -ForegroundColor Green
Write-Host \"     Key ID: \$(\$key.Id)\"
Write-Host '     Type: RSA-HSM'
Write-Host '     Size: 3072 (NIST SP 800-131A Rev 2 recommended)'

Write-Host ''
Write-Host '═══════════════════════════════════════════════════════════' -ForegroundColor Cyan
Write-Host '  Key Vault Ready for RSC-P Archival Encryption' -ForegroundColor Cyan
Write-Host '═══════════════════════════════════════════════════════════' -ForegroundColor Cyan
Write-Host ''
Write-Host 'NEXT STEPS:' -ForegroundColor Yellow
Write-Host '  1. In RSC-P: select Azure Key Vault encryption when'
Write-Host '     creating the archival location [3]'
Write-Host '  2. Provide Key Vault name and key information'
Write-Host '  3. Allowlist $KV_NAME.vault.azure.net on CDM clusters [3]'
Write-Host ''
Write-Host 'FIREWALL RULE REQUIRED [3]:' -ForegroundColor Red
Write-Host '  Allowlist: $KV_NAME.vault.usgovcloudapi.net'
Write-Host '  (Azure Gov Key Vault endpoint)'
Write-Host ''

# Export evidence
\$config = [PSCustomObject]@{
    KeyVaultName    = '$KV_NAME'
    ResourceGroup   = '$RG_NAME'
    Location        = '$LOCATION'
    SKU             = 'Premium (HSM)'
    PurgeProtection = 'Enabled'
    SoftDelete      = 'Enabled (90 days)'
    KeyName         = '$KEY_NAME'
    KeyType         = 'RSA-HSM'
    KeySize         = '3072'
    CreatedDate     = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    Source          = 'RSC-P User Guide [3]'
    CMMCControls    = 'MP.L2-3.8.x, SC.L2-3.13.x'
}
New-Item -ItemType Directory -Path './evidence' -Force | Out-Null
\$config | Export-Csv -Path './evidence/keyvault-config-$(date '+%Y%m%d').csv' -NoTypeInformation
Write-Host '✅ Evidence exported: ./evidence/keyvault-config-$(date '+%Y%m%d').csv' -ForegroundColor Cyan
"