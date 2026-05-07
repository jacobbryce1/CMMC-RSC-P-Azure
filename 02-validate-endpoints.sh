#!/bin/bash
#
# Script 02: Validate Azure Government Endpoint Connectivity
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Tests TCP 443 connectivity to all required RSC-P Azure Gov endpoints
# Source: RSC-P User Guide [3] — Azure US Gov URL table
# CMMC Reference: SC (System and Communications Protection)
#
# Usage: chmod +x 02-validate-endpoints.sh && ./02-validate-endpoints.sh
#

set -euo pipefail

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — Endpoint Connectivity Validation"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3] — Azure US Gov URL table"
echo "  CMMC Domain: SC (System & Communications Protection)"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Required endpoints per RSC-P User Guide [3]
ENDPOINTS=(
    "login.microsoftonline.us"
    "graph.microsoft.us"
    "graph.microsoftazure.us"
    "management.usgovcloudapi.net"
    "mcr.microsoft.com"
    "packages.microsoft.com"
    "acs-mirror.azureedge.net"
    "data.mcr.microsoft.com"
)

PASS_COUNT=0
FAIL_COUNT=0
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
RESULTS_FILE="./evidence/endpoint-validation-$(date '+%Y%m%d').csv"

# Create evidence directory with restricted permissions
mkdir -p ./evidence
chmod 700 ./evidence

# CSV header
echo "Endpoint,Port,Reachable,Status,TestDate" > "$RESULTS_FILE"

echo "  Testing ${#ENDPOINTS[@]} required endpoints on TCP 443..."
echo ""
printf "  %-45s %s\n" "ENDPOINT" "STATUS"
printf "  %-45s %s\n" "────────────────────────────────────────────" "──────"

for endpoint in "${ENDPOINTS[@]}"; do
    # Test connectivity using nc (netcat) with 5 second timeout
    if nc -z -w 5 "$endpoint" 443 2>/dev/null; then
        STATUS="PASS"
        PASS_COUNT=$((PASS_COUNT + 1))
        printf "  %-45s ✅ %s\n" "$endpoint" "$STATUS"
    else
        STATUS="FAIL"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        printf "  %-45s ❌ %s\n" "$endpoint" "$STATUS"
    fi
    
    # Write to evidence CSV
    echo "$endpoint,443,$([[ $STATUS == "PASS" ]] && echo "true" || echo "false"),$STATUS,$TIMESTAMP" >> "$RESULTS_FILE"
done

echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  Results: $PASS_COUNT passed, $FAIL_COUNT failed"
echo ""

if [ $FAIL_COUNT -gt 0 ]; then
    echo "  ⚠️  FAILED endpoints must be accessible before RSC-P"
    echo "  can operate in Azure Government. Open firewall rules"
    echo "  for these endpoints. [3]"
else
    echo "  ✅ All required Azure Government endpoints are reachable."
fi

echo ""
echo "  Evidence exported: $RESULTS_FILE"
echo ""
echo "  NOTE: *.cx.aks.containerservice.azure.us requires wildcard"
echo "  testing against your specific AKS cluster endpoint once"
echo "  Exocompute is deployed. Add a manual validation row to"
echo "  the evidence CSV after Exocompute is configured."
echo ""