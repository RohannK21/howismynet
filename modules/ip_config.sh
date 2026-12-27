#!/usr/bin/env bash

check_ip_config() {
    local v4="" v6=""
    if [[ -n $IFACE ]]; then
        v4=$(ip -4 -o addr show dev "$IFACE" 2>/dev/null | awk '{print $4; exit}')
        v6=$(ip -6 -o addr show dev "$IFACE" scope global 2>/dev/null | awk '{print $4; exit}')
    fi

    if [[ -n $v4 && $v4 != 169.254.* ]] || [[ -n $v6 ]]; then
        result "IP Configuration" PASS
    else
        CRITICAL=1
        result "IP Configuration" FAIL
        issue Error "No usable IP address is assigned." \
            "DHCP server not responding;Wrong static IP settings;Not joined to a network" \
            "Reconnect to the network or restart the router."
    fi
}
