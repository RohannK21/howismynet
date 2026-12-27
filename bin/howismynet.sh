#!/usr/bin/env bash
# howismynet - simple network diagnostics
set -uo pipefail

APP_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/howismynet"

for file in "$APP_DIR"/utils/{common,logger,reporter}.sh "$APP_DIR"/modules/*.sh; do
    source "$file"
done

if (( $# )); then
    log_error "no options needed. Just run: howismynet"
    exit 3
fi

missing=()
for tool in ip ping curl getent timeout tar; do have "$tool" || missing+=("$tool"); done
if (( ${#missing[@]} )); then
    print_issue Error "Missing tools: ${missing[*]}" \
        "Minimal Linux installation" \
        "On Ubuntu/WSL: sudo apt install iproute2 iputils-ping curl tar"
    exit 3
fi

header "how would I know bruh?! let's check..."
run_check check_interface "Network Interface"
run_check check_ip_config "IP Configuration"
run_check check_gateway "Default Gateway"
run_check check_connectivity "External Connectivity"
run_check check_dns "DNS Resolution"
run_check check_https "HTTPS Connectivity"
diagnosis
exit_code
status=$?
if (( HTTPS_OK || ICMP_OK || TCP_OK )); then
    offer_speedtest
    if (( SPEED_DONE )); then
        final_review
    elif (( ! SPEED_ASKED )); then
        internet_joke
    fi
else
    final_review
fi
exit "$status"
