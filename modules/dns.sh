#!/usr/bin/env bash

check_dns() {
    local name ok=0
    for name in "${DNS_TARGETS[@]}"; do
        timeout 5 getent ahosts "$name" >/dev/null 2>&1 && ok=$((ok + 1))
    done

    if (( ok == ${#DNS_TARGETS[@]} )); then
        result "DNS Resolution" PASS
    elif (( ok )); then
        result "DNS Resolution" WARN
        issue Warning "Some domain names did not resolve." \
            "Slow or flaky DNS server;DNS filtering" \
            "Try DNS server 1.1.1.1 or 8.8.8.8 if this continues."
    else
        result "DNS Resolution" FAIL
        issue Error "Domain names cannot be resolved." \
            "DNS server is down;Wrong DNS settings;No internet connection" \
            "Set your DNS server to 1.1.1.1 or 8.8.8.8."
    fi
}
