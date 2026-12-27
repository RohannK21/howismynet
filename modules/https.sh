#!/usr/bin/env bash

check_https() {
    local url code ok=0
    for url in "${HTTPS_TARGETS[@]}"; do
        code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$url" 2>/dev/null)
        [[ $code == 204 ]] && ok=$((ok + 1))
    done
    (( ok )) && HTTPS_OK=1

    if (( ok == ${#HTTPS_TARGETS[@]} )); then
        result "HTTPS Connectivity" PASS
    elif (( ok )); then
        result "HTTPS Connectivity" WARN
        issue Warning "One of the HTTPS test sites did not respond correctly." \
            "Site-specific blocking;Temporary server problem" \
            "No immediate action required."
    else
        result "HTTPS Connectivity" FAIL
        issue Error "Secure web requests are failing." \
            "Captive portal login page;Proxy or firewall;Wrong system clock;No internet" \
            "Open a browser to check for a login page, and check the date and time."
    fi
}
