#!/usr/bin/env bash

check_interface() {
    IFACE=$(ip route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
    [[ -z $IFACE ]] && IFACE=$(ip -6 route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
    [[ -z $IFACE ]] && IFACE=$(ip -o link show up 2>/dev/null | awk -F': ' '$2!="lo"{sub(/@.*/,"",$2); print $2; exit}')

    if [[ -n $IFACE ]] && [[ $(cat "/sys/class/net/$IFACE/operstate" 2>/dev/null) != down ]]; then
        result "Network Interface" PASS
    else
        CRITICAL=1
        result "Network Interface" FAIL
        issue Error "No active network interface was found." \
            "Wi-Fi or Ethernet is off;Cable unplugged;Missing network driver" \
            "Turn on Wi-Fi or reconnect the cable."
    fi
}
