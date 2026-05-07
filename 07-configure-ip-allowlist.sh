#!/bin/bash

#
# Script 07: Configure RSC-P IP Allowlist
# CMMC L2 RSC-P Gen2 Deployment
#
# Purpose: Documents IP Allowlist configuration for RSC-P
# Source: RSC-P User Guide [3] — "The IP allowlist enables RSC-P to restrict 
#         login access to a specified list of IPv4 addresses, address ranges, 
#         or subnets."
# CMMC Reference: AC (Access Control), SC (System & Communications Protection)
#
# Usage: chmod +x 07-configure-ip-allowlist.sh && ./07-configure-ip-allowlist.sh
#

echo ""
echo "═══════════════════════════════════════════════════════════"
echo "  CMMC L2 RSC-P Gen2 — IP Allowlist Configuration"
echo "═══════════════════════════════════════════════════════════"
echo ""
echo "  Source: RSC-P User Guide [3]"
echo "  'The IP allowlist enables RSC-P to restrict login access"
echo "   to a specified list of IPv4 addresses, address ranges,"
echo "   or subnets.' [3]"
echo ""
echo "  'Administrators can specify these addresses to block"
echo "   unauthorized login attempts and unauthenticated API"
echo "   calls.' [3]"
echo ""
echo "  CMMC Domains: AC.L2-3.1.x, SC.L2-3.13.x"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Collect IP ranges
IP_RANGES=()
echo "  Enter IPv4 addresses, ranges, or subnets to allowlist."
echo "  (Enter blank line when done)"
echo ""

while true; do
    read -p "  IP/Range/Subnet: " IP_INPUT
    if [ -z "$IP_INPUT" ]; then
        break
    fi
    IP_RANGES+=("$IP_INPUT")
done

if [ ${#IP_RANGES[@]} -eq 0 ]; then
    echo ""
    echo "  ⚠️  No IPs entered. Exiting."
    exit 1
fi

echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  PLANNED ALLOWLIST (${#IP_RANGES[@]} entries):"
echo ""
for ip in "${IP_RANGES[@]}"; do
    echo "    ✓ $ip"
done
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""
echo "  CONFIGURE IN RSC-P CONSOLE:"
echo ""
echo "  1. Log in to RSC-P as Administrator [3]"
echo "  2. Navigate to Settings > Security > IP Allowlist"
echo "  3. Add each entry listed above"
echo "  4. Save configuration"
echo ""
echo "  RESULT [3]:"
echo "  • Unauthorized login attempts: BLOCKED"
echo "  • Unauthenticated API calls:   BLOCKED"
echo ""
echo "─────────────────────────────────────────────────────────"
echo ""

# Export evidence

set -euo pipefail
mkdir -p ./evidence
chmod 700 ./evidence
OUTPUT="./evidence/ip-allowlist-plan-$(date '+%Y%m%d').csv"
echo "IPRange,ConfiguredIn,Purpose,CMMCControl,DatePlanned" > "$OUTPUT"
for ip in "${IP_RANGES[@]}"; do
    echo "$ip,RSC-P > Settings > Security > IP Allowlist,Block unauthorized login attempts and unauthenticated API calls [3],AC.L2-3.1.x SC.L2-3.13.x,$(date '+%Y-%m-%d')" >> "$OUTPUT"
done

echo "  ✅ IP Allowlist plan exported: $OUTPUT"
echo ""
echo "  After configuring in RSC-P, test by:"
echo "  1. Attempting login FROM an allowlisted IP (should succeed)"
echo "  2. Attempting login FROM a non-allowlisted IP (should be blocked)"
echo "  3. Attempting API call from non-allowlisted IP (should be blocked)"
echo "  4. Document results as CMMC evidence"
echo ""