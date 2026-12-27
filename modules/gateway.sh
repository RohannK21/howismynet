#!/usr/bin/env bash

check_gateway() {
    local route
    route=$(ip route show default 2>/dev/null | head -n1)
    [[ -z $route ]] && route=$(ip -6 route show default 2>/dev/null | head -n1)
    GATEWAY=$(awk '{for(i=1;i<NF;i++) if($i=="via"){print $(i+1); exit}}' <<< "$route")

    if [[ -z $route ]]; then
        CRITICAL=1
        result "Default Gateway" FAIL
        issue Error "There is no default route." \
            "DHCP gave no gateway;Incomplete manual setup;VPN changed the routes" \
            "Reconnect to the network or disconnect the VPN."
    elif [[ -z $GATEWAY ]] || ping_ok "$GATEWAY"; then
        # A route without "via" is point-to-point (VPN, mobile data)
        result "Default Gateway" PASS
    else
        result "Default Gateway" WARN
        issue Warning "The gateway $GATEWAY does not answer ping." \
            "Router ignores ICMP;Weak Wi-Fi signal;Router is busy or stuck" \
            "Ignore if browsing works. Otherwise restart the router."
    fi
}
