#!/usr/bin/env bash

check_connectivity() {
    local target replies=0
    for target in "${PING_TARGETS[@]}"; do
        ping_ok "$target" && replies=$((replies + 1))
    done
    (( replies )) && ICMP_OK=1
    for target in "${PING_TARGETS[@]}"; do
        tcp_ok "$target" 443 && { TCP_OK=1; break; }
    done

    if (( replies == ${#PING_TARGETS[@]} )); then
        result "External Connectivity" PASS
    elif (( ICMP_OK || TCP_OK )); then
        result "External Connectivity" WARN
        issue Warning "Some or all ICMP (ping) requests are not receiving responses." \
            "ICMP filtering;Firewall restrictions;Destination-specific filtering" \
            "No immediate corrective action required."
    else
        CRITICAL=1
        result "External Connectivity" FAIL
        issue Error "Nothing outside your network is reachable." \
            "ISP outage;Router has no WAN connection;Login page or firewall blocking traffic" \
            "Restart the router, then contact your ISP."
    fi
}
